# Actual Budget

Runs the Actual Budget sync server with a Docker volume for its data. The web UI listens on the target's loopback port 5006. Use an SSH tunnel or a trusted HTTPS proxy to access it remotely. Configure access during the first launch and back up the data volume separately.

From the repository root, with Docker Engine and the Compose plugin installed on the target:

```sh
ansible-playbook -i inventory.ini services/actual/deploy.yml
```
