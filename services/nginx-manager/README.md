# Nginx Proxy Manager

Runs the proxy with persistent storage for its configuration and certificates. The admin UI stays on loopback port 8180. Finish the image's initial account setup before changing the proxy listeners from their loopback defaults. Set ports and the proxy bind address for your own network through extra variables.

From the repository root, with Docker Engine and the Compose plugin installed on the target:

```sh
ansible-playbook -i inventory.ini services/nginx-manager/deploy.yml
```
