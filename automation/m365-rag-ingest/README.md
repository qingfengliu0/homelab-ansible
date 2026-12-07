# Microsoft 365 indexing

Schedule document ingestion and a separate calendar-related background job.

The packaged app must support `python -m app.sync` and `python -m app.calendar_job`. Configure authorized data access separately on the target system.

Use [the shared deployment instructions](../shared/README.md) with the `m365_rag_ingest` inventory group and `automation/m365-rag-ingest/deploy.yml`.
