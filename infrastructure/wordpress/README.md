# WordPress with Ansible

Ansible renders a WordPress and MariaDB Compose deployment. The database health check gates application startup, and the playbook then checks the WordPress login page. Both containers have dedicated persistent volumes.

Use a Linux target with Docker Engine and the Compose plugin. Review the image references and local web port in `settings.yml`. Store two different generated values as `wordpress_db_password` and `wordpress_db_root_password` in Ansible Vault.

```sh
ansible-playbook -i inventory.ini infrastructure/wordpress/deploy_wordpress.yml --extra-vars @secrets.yml --ask-vault-pass
```

The site binds to loopback. Open its local port or use an SSH tunnel and complete WordPress setup in the browser. The database is reachable only on the project network. Change database credentials in MariaDB and the application's settings together.
