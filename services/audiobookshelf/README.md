# Audiobookshelf

Keeps audiobooks on a read-only mount and gives Audiobookshelf a writable podcast directory for downloads. Place media under `/opt/homelab/audiobookshelf` on the target and set up libraries in the browser. Reach the target's loopback port 13378 through an SSH tunnel or a trusted reverse proxy.

From the repository root, with Docker Engine and the Compose plugin installed on the target:

```sh
ansible-playbook -i inventory.ini services/audiobookshelf/deploy.yml
```
