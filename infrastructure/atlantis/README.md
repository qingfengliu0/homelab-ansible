# Atlantis private sandbox

Ansible renders a Compose deployment and an operator-owned repository policy. The policy requires a reviewed PR before planning. Applies also require a mergeable PR and a current base branch. Merge checkout enables the base branch check.

Choose a tagged or digest-pinned `ghcr.io/runatlantis/atlantis` image as `atlantis_image`. Set `atlantis_repository` to a private sandbox repository and supply `atlantis_github_user`, `atlantis_github_token` and `atlantis_webhook_secret` through an encrypted variables file.

From the repository root, with Docker Engine and Compose installed on the Linux target:

```sh
ansible-playbook -i inventory.ini infrastructure/atlantis/deploy.yml --extra-vars @deploy-vars.yml --extra-vars @secrets.yml --ask-vault-pass
```

Atlantis binds to loopback. The playbook provisions its local service, persistent workspace and health check. The operator controls any VCS integration through the separate private sandbox.

[Atlantis command requirements](https://www.runatlantis.io/docs/command-requirements)
