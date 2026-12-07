# Anytype sync

Checks out a tagged Anytype sync deployment, sets advertised addresses and the Garage RPC secret, and starts the upstream Compose services. Install Docker Engine and Docker Compose 2.24.4 or newer on the target so Compose can replace the upstream transport port mappings.

Copy `vars.example.yml` to `vars.local.yml`. Generate the secret with `openssl rand -hex 32`, add it to the file, and encrypt the file with `ansible-vault encrypt`. The example advertises and binds client transports to loopback. To connect trusted LAN clients, set the intended address in both `anytype_bind_address` and `anytype_external_hosts`.

```sh
ansible-playbook -i inventory.ini services/anytype/deploy.yml -e @services/anytype/vars.local.yml --ask-vault-pass
```

Keep the generated Anytype client configuration and persistent data on the target. See the upstream guide for client setup.

[Upstream Anytype documentation](https://github.com/anyproto/any-sync-dockercompose)
