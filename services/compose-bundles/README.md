# Deploying upstream Compose bundles

These services in my homelab follow a similar workflow. I keep a service's Compose bundle with its local settings, validate the configuration on the target, and use Ansible to apply it. An optional TCP check waits for a listener after deployment.

| Stack | Upstream project |
| --- | --- |
| `automatisch` | [Automatisch](https://github.com/automatisch/automatisch) |
| `hashicorp-vault` | [HashiCorp Vault](https://github.com/hashicorp/vault) |
| `opencve` | [OpenCVE](https://github.com/opencve/opencve) |
| `open-webui-pipelines` | [Open WebUI Pipelines](https://github.com/open-webui/pipelines) |
| `plane` | [Plane](https://github.com/makeplane/plane) |
| `planka` | [Planka](https://github.com/plankanban/planka) |
| `scrypted` | [Scrypted](https://github.com/koush/scrypted) |
| `splunk` | [Splunk Docker](https://github.com/splunk/docker-splunk) |
| `vikunja` | [Vikunja](https://github.com/go-vikunja/vikunja) |

Prepare a bundle on your controller with the upstream manifest named `compose.yml`. Keep the bundle outside this repository. Include any assets required by the manifest, choose which service ports to bind, and test changes on a disposable host first. Docker Engine and the Compose v2 plugin should already be installed on that host.

Run the playbook from the repository root.

```sh
ansible-playbook -i inventory.ini services/compose-bundles/deploy.yml \
  -e stack=planka -e bundle_source=/absolute/path/to/planka-bundle
```

If the bundle publishes a port on the target's loopback interface, pass `-e health_port=3000` with the actual port. The target copy is stored under `/opt/<stack>/` with access limited to root. Compose images and application settings come from the supplied bundle.
