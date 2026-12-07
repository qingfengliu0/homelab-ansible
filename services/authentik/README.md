# authentik

Runs a server and worker backed by PostgreSQL. Generate each secret separately with `openssl rand -hex 32`. Open loopback port 9000 through SSH and complete the initial setup. Deploy any external outposts manually.

[Upstream installation guide](https://docs.goauthentik.io/install-config/install/docker-compose/)

From the repository root, with Docker Engine and the Compose plugin installed on the target:

Copy `vars.example.yml` to `vars.local.yml`, fill in the required values, and encrypt that file with `ansible-vault encrypt`. The sample values are placeholders.

```sh
ansible-playbook -i inventory.ini services/authentik/deploy.yml -e @services/authentik/vars.local.yml --ask-vault-pass
```
