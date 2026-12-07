# Pi-hole with Ansible

Ansible renders a Pi-hole v6 Compose project with persistent configuration, a private administrator setting, an example local DNS record and a browser readiness check. The DNS listener and web console bind to loopback on non-default ports for an isolated demo.

On a Linux target with Docker Engine and Compose, select a tagged or digest-pinned v6 `pihole/pihole` image as `pihole_image`. Set a generated `pihole_admin_password` in Ansible Vault. Adjust the example hosts list in `settings.yml` or pass overrides. Supply `pihole_dns_upstreams` when you want to choose an upstream resolver explicitly.

```sh
ansible-playbook -i inventory.ini infrastructure/pihole/deploy_pihole.yml --extra-vars @deploy-vars.yml --extra-vars @secrets.yml --ask-vault-pass
```

On the target, query the local example with `dig @127.0.0.1 -p 1053 demo.test` or open the console on loopback port 8081.

[Pi-hole Docker settings](https://docs.pi-hole.net/docker/configuration/)
