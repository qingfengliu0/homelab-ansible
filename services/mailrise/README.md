# Mailrise

Routes local SMTP messages to an operator-configured Apprise destination. Use `alerts@example.com` as the recipient and loopback port 8025 as the SMTP endpoint on the target. The destination URL may contain credentials, so keep it in the encrypted variables file.

From the repository root, with Docker Engine and the Compose plugin installed on the target:

Copy `vars.example.yml` to `vars.local.yml`, fill in the required values, and encrypt that file with `ansible-vault encrypt`. The sample values are placeholders.

```sh
ansible-playbook -i inventory.ini services/mailrise/deploy.yml -e @services/mailrise/vars.local.yml --ask-vault-pass
```
