# Netdisco

Deploys the Netdisco database, initialization job, discovery worker and web UI for an authorized network inventory. Generate the database password with `openssl rand -hex 24` and supply the read-only community configured on your own devices. Reach the UI over SSH on the target's loopback port 5000. Before connecting a reverse proxy, create an administrator in the UI and disable guest access in the generated `netdisco/config/deployment.yml`. Discovery targets are configured separately by the operator.

[Upstream setup and PostgreSQL upgrade guidance](https://github.com/netdisco/netdisco-docker)

From the repository root, with Docker Engine and the Compose plugin installed on the target:

Copy `vars.example.yml` to `vars.local.yml`, fill in the required values, and encrypt that file with `ansible-vault encrypt`. The sample values are placeholders.

```sh
ansible-playbook -i inventory.ini services/netdisco/deploy.yml -e @services/netdisco/vars.local.yml --ask-vault-pass
```
