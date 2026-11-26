# Laundry Analytics Platform



## Project Overview



An end-to-end analytics engineering proof of concept designed for a multi-location laundry business, using Google Cloud Platform, BigQuery, Python and dbt Core.



The project demonstrates a scalable approach to data warehouse ownership, financial reporting, automated data quality and reliable ELT processing.



## Business Scope



- 2 laundry stores

- 2 operating companies

- 4 customers

- POS and accounting source systems

- Revenue, operating costs, profit and margin reporting



All source data is synthetic.



## Technology Stack



- Google Cloud Platform

- Google Cloud Storage

- Google BigQuery

- Python

- dbt Core

- GoogleSQL

- Git

- PowerShell



## Data Architecture



CSV Sources → Python Ingestion → Google Cloud Storage → BigQuery Bronze → dbt Silver → dbt Gold



### Bronze Layer



Raw source data with explicit schemas, ingestion timestamps, source file references and execution identifiers.



### Silver Layer



Data type enforcement, standardization, deduplication and data integrity validation.



### Gold Layer



Business-ready dimensional models, partitioned fact tables and a centralized financial data mart.





## Data Lineage



The following dbt lineage graph illustrates the end-to-end dependencies across the Bronze, Silver and Gold layers of the data warehouse.



![dbt Data Lineage](./images/dbt_lineage.png)



The dependency graph provides:



- End-to-end data traceability.

- Automated dependency resolution.

- Impact analysis for model changes.

- Transparent transformation logic.

- Visibility across all Medallion layers.



## Key Engineering Capabilities



- Configuration-driven ingestion

- Raw file preservation

- Idempotent Bronze full-refresh loads

- Explicit schema validation

- Incremental MERGE transformations

- Historical transaction corrections

- Partitioning and clustering

- Automated data quality tests

- Financial reconciliation

- Source freshness monitoring

- Data lineage and documentation

- Query consumption monitoring

- Sequential pipeline orchestration

- Git version control



## Financial Data Mart



The mart_store_performance model provides one record per store per business date.



| Metric | Definition |

|---|---|

| Revenue | Total recorded sales |

| Costs | Total recorded operating costs |

| Profit | Revenue minus costs |

| Margin | Profit divided by revenue, multiplied by 100 |



Margin is non-additive and must be recalculated using aggregated revenue and profit.



## Expected Financial Results



| Metric | Initial Load | Incremental Load |

|---|---:|---:|

| Revenue | $2,000 | $2,150 |

| Costs | $600 | $600 |

| Profit | $1,400 | $1,550 |

| Margin | 70.00% | 72.09% |



## Data Quality



The framework validates uniqueness, completeness, referential integrity, financial business rules, data mart granularity and reconciliation across all Medallion layers.



A deliberately introduced referential integrity failure demonstrates automated error detection.


### Automated Data Quality Results


The following execution demonstrates successful model
materialization and automated data quality validation.

![dbt Build Results](./images/dbt_build.png)


## Pipeline Execution



Execute run_pipeline.ps1 from PowerShell after configuring GCP credentials, the project identifier, the storage bucket and the dbt profile.



## Documentation



The dbt documentation site provides a data catalog, column descriptions, dependency graphs and data quality test definitions.



Generate documentation using dbt docs generate and launch the local site using dbt docs serve.



## Production Considerations



The POC intentionally simplifies infrastructure and source systems. Production enhancements would include API-based ingestion, source-level change tracking, dedicated service identities, environment isolation, CI/CD, centralized alerting and scheduled orchestration.



Power BI visualization development is outside the project scope.



## Conclusion



This project demonstrates how a reliable, documented and financially consistent analytics platform can be implemented using BigQuery and dbt, providing a foundation for business intelligence and AI-assisted analytics.

