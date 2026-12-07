# Qdrant

Deploy a dedicated Qdrant systemd service with persistent vector storage and snapshot directories. The HTTP and gRPC interfaces bind to loopback.

Package `bin/qdrant` for your target architecture. The template renders the service configuration and disables telemetry.

Use [the shared deployment instructions](../shared/README.md) with the `qdrant` inventory group and `automation/qdrant/deploy.yml`.
