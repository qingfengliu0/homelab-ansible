# Kindle notes indexing

Run a loopback web service, periodic notes ingestion and a daily quote-selection job.

The packaged app must provide `app.main:app`, the `app.sync` module and the `app.daily_quotes` module. Any source data or output destinations are operator configuration.

Use [the shared deployment instructions](../shared/README.md) with the `kindle_rag_ingest` inventory group and `automation/kindle-rag-ingest/deploy.yml`.
