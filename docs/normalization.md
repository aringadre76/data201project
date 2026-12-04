# AQS PM2.5 Normalization Notes

The source ZIPs are preserved as raw evidence. The four database tables are a normalized analytical model, not a byte-for-byte copy of the wide source rows.

## Starting dependencies

- Site natural identifier: `(state_code, county_code, site_number)` determines the site's coordinates, setting, land use, dates, agency, and locality.
- Monitor natural identifier: `(site, parameter_code, poc)` determines the monitor's first/last sampling period, monitor type, agencies, network, method code, scale, and QA flags.
- A daily source row is identified by its monitor plus local date, duration, standard, event treatment, and method code. Other daily values belong to that observation.
- An annual source row is identified by its monitor plus year, duration, standard, metric, event treatment, and method description. Annual statistics and completeness/certification fields belong to that summary.

## 1NF

The database rows have one value per column and one record per row. The EPA monitor metadata fields `Exclusions` and `Monitoring Objective` contain semicolon-separated lists for some monitors. They are not loaded into the relational monitor table as single strings. They remain available in the source ZIP if a future analysis needs them, at which point they should be expanded into bridge tables. Blank values are imported as SQL NULL.

## 2NF

Site and monitor properties are stored separately from measurement facts. Site attributes are identified by the complete natural key `(state_code, county_code, site_number)`. Monitor uniqueness is enforced by `(site_id, parameter_code, poc)`, where `site_id` references that source-identified site. This avoids assigning a site or monitor attribute based on only part of its identifier. Daily and annual measurements are kept in separate fact tables because they have different time grains and summary definitions. The fact tables use surrogate primary keys because some source-grain fields can be blank; their source-grain components remain available for analytical selection.

## 3NF

- `monitor.site_id` references `site`; locality fields are not repeated in every monitor or fact row.
- State and county names are omitted because they are determined by the corresponding codes. Geographic coordinates and location descriptors remain at site level.
- AQS `Parameter Name` is omitted from the monitor table because parameter code 88101 is the fixed PM2.5 scope. Method names paired with method codes are omitted from monitor and daily tables; the annual file's method name is kept because that source has no method code.
- The scale definition is omitted where it is functionally dependent on measurement scale. File extraction dates are provenance for the source files, not attributes of the site/monitor entities.
- Observation summaries, annual standards, event handling, and completeness values remain with their respective fact rows. Do not join daily and annual fact tables by monitor alone.

The site and monitor tables retain source natural identifiers as unique constraints alongside surrogate integer primary keys. This makes foreign-key joins compact while preserving source-level traceability. The fact tables use surrogate primary keys, but their source-grain combinations are not declared as unique constraints in the schema. The preparation validation checks for duplicate candidate keys; the current generated validation report records zero daily duplicates and zero annual duplicates in each year. This is a data validation result, not a uniqueness guarantee enforced by the database.
