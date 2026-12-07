# Zabbix with Ansible

The playbook deploys PostgreSQL, Zabbix server and the Nginx frontend on a Linux host using Docker Compose. PostgreSQL must be healthy before the application containers start. Ansible polls the Zabbix API to confirm the frontend is ready.

Set `zabbix_server_image` and `zabbix_web_image` to matching tags or digests of the official PostgreSQL-backed images. Set `zabbix_postgres_image` to a supported PostgreSQL image compatible with those tags. This template uses the PostgreSQL 17 and earlier data path. Set a generated `zabbix_postgres_password` in Ansible Vault.

```sh
ansible-playbook -i inventory.ini infrastructure/zabbix/deploy_zabbix.yml --extra-vars @deploy-vars.yml --extra-vars @secrets.yml --ask-vault-pass
```

The server and frontend bind to loopback. Complete initial administrator password setup in the local frontend before connecting any clients. PostgreSQL data persists in the Compose volume. Handle database password changes in PostgreSQL and the application settings together.

[Zabbix container deployment](https://www.zabbix.com/documentation/7.0/en/manual/installation/containers)
