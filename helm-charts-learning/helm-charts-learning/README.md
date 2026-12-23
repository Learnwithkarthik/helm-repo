# Helm Charts — from zero to advanced
A hands-on course for students with or without IT experience. Every lab is independent and uses NGINX, a small web server, instead of requiring you to write application code.

## Start here
Imagine a restaurant: the recipe is the template, ingredient quantities are values, the recipe book's title is Chart.yaml, and a prepared meal is a release. Kubernetes actually runs the application. Helm prepares the configuration and manages the installed release.

**తెలుగులో:** Template అంటే reusable structure; values అంటే మన input; Chart అంటే package; Release అంటే install చేసిన chart instance.

| Level | What you will learn | Start here |
|---|---|---|
| Beginner | Kubernetes YAML → Helm, rendering, DEV/STAGING/PROD, upgrade, rollback, uninstall | [Beginner](beginner/README.md) |
| Intermediate | Nested values, conditions, loops, helpers, ConfigMap, Secret reference, probes, resource requests | [Intermediate](intermediate/README.md) |
| Advanced | Subcharts, autoscaling, hooks, tests, schema validation, checksums, optional ingress, package and CI | [Advanced](advanced/README.md) |

## Prerequisites
Open an iximiuz Kubernetes playground with a Linux terminal (dev-machine) and a cluster. Use a personal lab, not production. Run:
```bash
helm version
kubectl get nodes
kubectl config current-context
```
If nodes are Ready and Helm prints a version, proceed. Commands use Bash and Helm's standard chart v2 format. No cloud account, load balancer or custom registry is needed. Image pulls need internet access from the cluster.

## How to use this repository
Download or clone, then enter its root folder. Follow the README in each level from top to bottom. Do not run every command at once. Read its purpose, run it, compare results, and move on.
```bash
git clone YOUR-REPOSITORY-URL
cd helm-charts-learning
```
Replace the example URL with your actual GitHub URL.

## Basic vocabulary
- Pod: where a container runs.
- Deployment: maintains the desired number of application pods.
- Service: stable network address for a group of pods.
- Namespace: logical grouping of Kubernetes resources.
- Chart: Helm package; Release: a named installation of a chart; Revision: saved release configuration.
- Template: YAML with Helm expressions; Values: configuration inputs; Rendering: replacing expressions with actual values.

## Standard workflow
```mermaid
flowchart TD
    A[Normal Kubernetes YAML] --> B[Choose configurable fields]
    B --> C[Chart.yaml + values.yaml + templates]
    C --> D[helm lint: check]
    D --> E[helm template: preview]
    E --> F[helm install: deploy]
    F --> G[kubectl get: verify]
    G --> H[helm upgrade: update]
    H --> I[helm history / rollback]
```
Lint and rendering do not create resources. They do not guarantee that the Kubernetes API will accept every manifest or that containers will start.

## Additional notes
- Commands use dedicated namespaces and distinct labels to avoid mixing applications.
- Chart version and image tag are different. Updating appVersion alone does not pin the image.
- Output examples illustrate expected results; your pod names, timestamps and readiness may differ.
- [Troubleshooting](TROUBLESHOOTING.md) | [Command reference](CHEATSHEET.md)
- Run `bash scripts/validate.sh` from the root when Helm is available to lint and render all supplied configurations without touching a cluster.
- This is an educational repository, not a security-hardened production deployment.
- Authoring checks: plain YAML parsing, JSON schema validation and archive integrity were checked. Actual Helm lint/render and live deployment must be run in your lab; the authoring environment did not have Helm or Kubernetes installed.
