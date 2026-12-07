# Immich

Deploys Immich with its machine-learning worker, cache, and PostgreSQL with VectorChord. Generate the database password with `openssl rand -hex 24`. Reach the initial setup on the target's loopback port 2283. The database volume belongs on local storage. Back up the database and media independently.

[Upstream requirements and upgrade guidance](https://docs.immich.app/install/requirements/)

From the repository root, with Docker Engine and the Compose plugin installed on the target:

Copy `vars.example.yml` to `vars.local.yml`, fill in the required values, and encrypt that file with `ansible-vault encrypt`. The sample values are placeholders.

```sh
ansible-playbook -i inventory.ini services/immich/deploy.yml -e @services/immich/vars.local.yml --ask-vault-pass
```
