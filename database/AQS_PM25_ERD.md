# EPA AQS PM2.5 Relational Schema

```mermaid
erDiagram
    SITE ||--o{ MONITOR : hosts
    MONITOR ||--o{ DAILY_OBSERVATION : reports
    MONITOR ||--o{ ANNUAL_MONITOR_SUMMARY : summarizes

    SITE {
        int site_id PK
        char state_code UK
        char county_code UK
        varchar site_number UK
        decimal latitude
        decimal longitude
        varchar land_use
        varchar location_setting
        varchar city_name
        varchar cbsa_name
    }

    MONITOR {
        int monitor_id PK
        int site_id FK
        char parameter_code
        smallint poc
        smallint first_year_of_data
        date last_sample_date
        varchar monitor_type
        varchar reporting_agency
        varchar measurement_scale
    }

    DAILY_OBSERVATION {
        bigint daily_observation_id PK
        int monitor_id FK
        date date_local
        varchar sample_duration
        varchar pollutant_standard
        varchar event_type
        decimal arithmetic_mean
        decimal first_max_value
        smallint aqi
    }

    ANNUAL_MONITOR_SUMMARY {
        bigint annual_summary_id PK
        int monitor_id FK
        smallint summary_year
        varchar sample_duration
        varchar pollutant_standard
        varchar metric_used
        varchar event_type
        decimal arithmetic_mean
        decimal percentile_95
        decimal observation_percent
        varchar completeness_indicator
        varchar certification_indicator
    }
```

The source natural identifiers remain as unique keys alongside surrogate primary keys. The daily and annual facts reference the shared `monitor` table but retain separate grains.
