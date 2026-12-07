# Nextcloud

Runs Nextcloud with MariaDB and Redis. Generate the three passwords separately with `openssl rand -hex 24`. Sign in to the target's loopback port 8181 with the configured admin account. For a reverse proxy, set `nextcloud_trusted_domains` and `nextcloud_trusted_proxies` for your own network. Choose an image tag compatible with any data you are upgrading.

[Upstream container configuration](https://github.com/nextcloud/docker)

From the repository root, with Docker Engine and the Compose plugin installed on the target:

Copy `vars.example.yml` to `vars.local.yml`, fill in the required values, and encrypt that file with `ansible-vault encrypt`. The sample values are placeholders.

```sh
ansible-playbook -i inventory.ini services/nextcloud/deploy.yml -e @services/nextcloud/vars.local.yml --ask-vault-pass
```
