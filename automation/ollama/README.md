# Ollama

Deploy a dedicated Ollama systemd service. The example binds to loopback and uses a persistent model directory.

Package `bin/ollama` plus any matching runtime libraries for your target architecture. Preserve the relative layout expected by the binary. Models are provisioned separately by the operator.

Use [the shared deployment instructions](../shared/README.md) with the `ollama` inventory group and `automation/ollama/deploy.yml`.
