
import os
import csv
import logging
import uuid

from pathlib import Path
from datetime import datetime, timezone
from google.cloud import storage, bigquery

# Configuration
PROJECT_ID = os.environ["GCP_PROJECT_ID"]
BUCKET_NAME = os.environ["GCS_BUCKET_NAME"]
DATASET = "bronze"
LOCATION = "US"

DATA_DIR = Path(__file__).resolve().parents[1] / "data"

RUN_ID = uuid.uuid4().hex
INGESTED_AT = datetime.now(timezone.utc)

# Source configuration
SOURCES = {
    "stores": ["store_id", "store_name", "company"],
    "customers": ["customer_id", "customer_name", "store_id"],
    "sales": [
        "sale_id", "sale_date", "store_id",
        "customer_id", "amount"
    ],
    "costs": [
        "cost_id", "cost_date", "store_id",
        "category", "amount"
    ]
}

# Initialize GCP clients
storage_client = storage.Client(project=PROJECT_ID)

bq_client = bigquery.Client(
    project=PROJECT_ID,
    location=LOCATION
)

# Logging configuration
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s"
)


def ingest_source(source_name, columns):

    file_path = DATA_DIR / f"{source_name}.csv"

    # Validate source file
    with file_path.open(encoding="utf-8-sig") as file:
        reader = csv.DictReader(file)

        if reader.fieldnames != columns:
            raise ValueError(
                f"Invalid schema: {file_path.name}"
            )

        expected_rows = sum(1 for _ in reader)

    # Step 1: Upload original file to GCS
    blob_name = f"landing/{source_name}/{RUN_ID}/{file_path.name}"

    bucket = storage_client.bucket(BUCKET_NAME)
    blob = bucket.blob(blob_name)
    blob.upload_from_filename(str(file_path))

    uri = f"gs://{BUCKET_NAME}/{blob_name}"

    logging.info("Uploaded: %s", uri)

    # Step 2: Define BigQuery tables
    raw_table = f"{PROJECT_ID}.{DATASET}.raw_{source_name}"

    staging_table = (
        f"{PROJECT_ID}.{DATASET}."
        f"_load_{source_name}_{RUN_ID}"
    )

    # Preserve source values as STRING in Bronze
    schema = [
        bigquery.SchemaField(column, "STRING")
        for column in columns
    ]

    job_config = bigquery.LoadJobConfig(
        schema=schema,
        source_format=bigquery.SourceFormat.CSV,
        skip_leading_rows=1,
        write_disposition="WRITE_TRUNCATE",
        max_bad_records=0
    )

    try:

        # Step 3: Load GCS file into temporary staging
        load_job = bq_client.load_table_from_uri(
            uri,
            staging_table,
            job_config=job_config
        )

        load_job.result()

        if load_job.output_rows != expected_rows:
            raise ValueError(
                f"Row count mismatch: {source_name}"
            )

        # Step 4: Publish Bronze table with audit metadata
        query = f"""
            CREATE OR REPLACE TABLE `{raw_table}` AS
            SELECT
                *,
                @ingested_at AS _ingested_at,
                @source_file AS _source_file,
                @run_id AS _run_id
            FROM `{staging_table}`
        """

        query_config = bigquery.QueryJobConfig(
            query_parameters=[
                bigquery.ScalarQueryParameter(
                    "ingested_at", "TIMESTAMP", INGESTED_AT
                ),
                bigquery.ScalarQueryParameter(
                    "source_file", "STRING", uri
                ),
                bigquery.ScalarQueryParameter(
                    "run_id", "STRING", RUN_ID
                )
            ]
        )

        bq_client.query(
            query,
            job_config=query_config
        ).result()

        logging.info(
            "SUCCESS | %s | Rows: %s",
            raw_table,
            expected_rows
        )

    finally:

        # Remove temporary staging table
        bq_client.delete_table(
            staging_table,
            not_found_ok=True
        )


def main():

    logging.info("Pipeline started | Run ID: %s", RUN_ID)

    for source_name, columns in SOURCES.items():
        ingest_source(source_name, columns)

    logging.info("Pipeline completed successfully")


if __name__ == "__main__":
    main()
