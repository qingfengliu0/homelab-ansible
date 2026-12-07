# Dashy

Installs a self-hosted dashboard with a starter link to public documentation. Edit `user-data/conf.yml` under the target deployment directory to add your own links. The dashboard listens on the target's loopback port 4000.

From the repository root, with Docker Engine and the Compose plugin installed on the target:

```sh
ansible-playbook -i inventory.ini services/dashy/deploy.yml
```
