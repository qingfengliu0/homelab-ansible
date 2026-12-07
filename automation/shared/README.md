# Deploy applications from local artifacts

These playbooks stage a trusted operator-provided archive, prepare a content-addressed release, switch the active symlink and manage systemd services or timers. Re-running with an unchanged artifact skips extraction and dependency installation.

Use a Linux target with systemd, sudo access, and tar and gzip. Python applications also need Python 3 with virtual-environment support on the target. Add your host to the inventory group named in the project README.

## Prepare the artifact

- For a Python application, put the importable source, `requirements.txt` and a `wheelhouse/` of compatible runtime wheels at the archive root. List package names and versions in `requirements.txt` and include their dependencies in the wheelhouse. The deployment runs pip with `--no-index`.
- For Ollama or Qdrant, place the executable and any required runtime files at the archive paths listed in the project README.
- Create a gzip-compressed tar archive, compute its SHA-256 and provide both inputs from the Ansible control node. Use archives you have built or verified, with directories and runtime files readable by the service account.

Run from the repository root. The paths and digest keys are examples to replace with your own artifact and inventory.

```sh
ansible-playbook -i inventory.ini automation/youtube-rag-ingest/deploy.yml \
  -e artifact_archive=/path/to/application.tar.gz \
  -e artifact_sha256=YOUR_ACTUAL_SHA256
```

If your Python app needs settings, provision `/etc/<service>/service.env` on the target separately, with root ownership and mode `0600`. Set its writable paths under `APP_STATE_DIRECTORY`, which points to the systemd-managed state directory. Release files and application code run read-only under a dedicated system user. Keep application data and credentials out of deployment archives.

The sample web endpoints bind to loopback. Calendar expressions use the target's local timezone. Runbooks can use `systemctl status <service>-<unit>.service` and `systemctl list-timers` to inspect the deployment.

## Syntax check

```sh
ansible-playbook -i localhost, automation/youtube-rag-ingest/deploy.yml --syntax-check
```

A live deployment requires your Linux target and application artifact.
