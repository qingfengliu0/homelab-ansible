# Linux monitoring with Ansible

The role deploys Prometheus, Alertmanager and Grafana using Docker Compose. It provisions the Grafana data source, scrapes the stack's own metrics and raises an alert when a scrape target is down for two minutes. Alertmanager keeps the example alerts in its local UI.

From the repository root, use the shared inventory with a Linux host that has Docker Engine and the Compose plugin. Provide tagged or digest-pinned `monitoring_prometheus_image`, `monitoring_alertmanager_image` and `monitoring_grafana_image` references through your deployment variables. Store a generated `monitoring_grafana_admin_password` in Ansible Vault.

```sh
ansible-playbook -i inventory.ini infrastructure/monitoring/site.yml --extra-vars @deploy-vars.yml --extra-vars @secrets.yml --ask-vault-pass
```

Prometheus, Alertmanager and Grafana bind to loopback. Add trusted Linux exporter addresses to `monitoring_metrics_targets` to extend scraping. Grafana uses the administrator password during initial database setup. Rotate that password from Grafana once its database is initialized.

[Prometheus configuration reference](https://prometheus.io/docs/prometheus/latest/configuration/configuration/)
