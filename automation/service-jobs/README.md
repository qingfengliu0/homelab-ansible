# Deploying background services and scheduled reports

These are the Ansible parts of three application deployments. They use the same artifact installation and systemd tasks as the indexing projects.

| Playbook | What it configures |
| --- | --- |
| `opencve-reporter.yml` | One-shot jobs and timers for CVE feed sync and periodic reports. |
| `portfolio-dashboard.yml` | Separate web and worker services for one Python release. The web process defaults to a loopback listener. |
| `cve-inventory-report.yml` | A daily summary timer for an offline asset-to-CVE comparison. |

Supply your own compatible application archive and its SHA-256 digest. Check that the archive provides the entry points in `indexer_units` and put any service settings in the corresponding host-side environment file. The [shared playbook documentation](../shared/) describes the archive layout, target requirements, and verification commands.

```sh
ansible-playbook -i inventory.ini automation/service-jobs/portfolio-dashboard.yml -e @artifact.local.yml
```
