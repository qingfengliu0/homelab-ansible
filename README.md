# Homelab automation

I use Ansible and PowerShell to deploy self-hosted services, schedule background jobs, monitor the lab, and maintain Windows systems.

## Start here

- [WordPress](infrastructure/wordpress/) shows how a playbook renders a Compose project, handles database configuration, and checks that the app starts.
- [Monitoring](infrastructure/monitoring/) shows a Prometheus deployment with alert rules and readiness checks.
- [YouTube transcript indexing](automation/youtube-rag-ingest/) shows how I deploy a Python release, keep its data on disk, and schedule recurring work with systemd.

## Project directory

| Area | Projects |
| --- | --- |
| Infrastructure | [Atlantis](infrastructure/atlantis/), [Pi-hole](infrastructure/pihole/), [Prometheus](infrastructure/monitoring/), [WordPress](infrastructure/wordpress/), [Zabbix](infrastructure/zabbix/) |
| Self-hosted services | [Actual](services/actual/), [Anytype](services/anytype/), [Audiobookshelf](services/audiobookshelf/), [Authentik](services/authentik/), [Dashy](services/dashy/), [Immich](services/immich/), [Mailrise](services/mailrise/), [Netdisco](services/netdisco/), [Nextcloud](services/nextcloud/), [Nginx Proxy Manager](services/nginx-manager/) |
| Upstream Compose bundles | [Automatisch, HashiCorp Vault, OpenCVE, Open WebUI Pipelines, Plane, Planka, Scrypted, Splunk and Vikunja](services/compose-bundles/) |
| Indexing and search | [GitHub repos](automation/github-repo-rag/), [Kindle](automation/kindle-rag-ingest/), [Microsoft 365](automation/m365-rag-ingest/), [Obsidian](automation/obsidian-qdrant-sync/), [YouTube transcripts](automation/youtube-rag-ingest/), [Ollama](automation/ollama/), [Qdrant](automation/qdrant/) |
| Systemd jobs | [CVE reporting jobs and a portfolio dashboard](automation/service-jobs/) |
| Windows PowerShell | [SonicWall configuration backups](windows/sonicwall-backup/), [win-acme for RD Gateway and IIS](windows/win-acme-ssl/) |

## Try an Ansible example

Install Ansible on your controller and install the shared collections required by the Compose examples.

```sh
ansible-galaxy collection install -r collections/requirements.yml
ansible-inventory -i inventory.example.ini --graph
ansible-playbook -i inventory.example.ini --syntax-check infrastructure/wordpress/deploy_wordpress.yml
```

Use the example inventory for syntax checks. For a real deployment, copy it to a local inventory, replace the example address with a test host you manage, and follow the service README. Add the target to the inventory group named by the example. Provide images, private variables, API settings, and any application archive through the example's documented inputs. Store local inventories, environment files, and Vault credentials outside version control.

The examples cover the automation workflows. Each project README documents its inputs, prerequisites, and intended test environment.
