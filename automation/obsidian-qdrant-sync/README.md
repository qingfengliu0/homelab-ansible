# Obsidian notes indexing

Deploy a loopback editing endpoint and periodic note-to-vector-store synchronization.

The packaged app must provide `app.main:app` and `python -m app.sync`. Point the application at notes in a service-readable directory outside user homes. Write local state under its managed state directory and configure its vector-store connection on the target.

Use [the shared deployment instructions](../shared/README.md) with the `obsidian_qdrant_sync` inventory group and `automation/obsidian-qdrant-sync/deploy.yml`.
