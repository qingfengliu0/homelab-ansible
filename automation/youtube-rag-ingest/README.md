# YouTube transcript indexing

Run the transcript web service on loopback and resync saved entries on a timer.

The packaged app must provide `app.main:app` and `python -m app.sync`. Supply video sources through the app separately.

Use [the shared deployment instructions](../shared/README.md) with the `youtube_rag_ingest` inventory group and `automation/youtube-rag-ingest/deploy.yml`.
