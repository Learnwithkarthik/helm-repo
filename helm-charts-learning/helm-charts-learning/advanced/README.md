# Advanced — production-oriented building blocks
This is still a lab. Start in the repository root. Topics build on the intermediate chart; each uses a separate release.

## 1. Schema and validation
```bash
cd advanced/platform-chart
helm lint .
helm template web-adv . -n helm-adv
helm template web-adv . --set replicas=wrong
```
The last command is deliberately invalid and should fail. values.schema.json defines types and basic bounds. It cannot express every Kubernetes constraint; for example maxReplicas must be at least minReplicas. NGINX actually listens on port 80; do not change containerPort arbitrarily without configuring the application itself.

## 2. Install and test
```bash
helm install web-adv . -n helm-adv --create-namespace --wait --timeout 5m
helm test web-adv -n helm-adv --timeout 2m
kubectl get deployment,pods,svc -n helm-adv
```
A Helm test hook creates a short-lived BusyBox pod that sends HTTP GET to the Service. It exits successfully only if the request succeeds. A successful test pod is deleted by hook policy. This tests basic connectivity, not business logic.

## 3. Subchart and lifecycle hook
```bash
helm dependency list .
helm template web-adv . -n helm-adv -f values-features.yaml
helm upgrade web-adv . -n helm-adv -f values-features.yaml --wait --timeout 5m
kubectl get deployment -n helm-adv
```
Expected: web-adv and web-adv-worker. The optional worker chart is already bundled under charts/worker; it needs no remote repository. The worker is just another NGINX container for learning, not a real queue processor. The parent switches the dependency on using worker.enabled.

hooks.enabled creates a post-install/post-upgrade Job to check HTTP. Successful hook Jobs are cleaned up; failed ones may be available briefly (TTL 300 seconds). Use `kubectl get jobs -n helm-adv` and `kubectl logs job/web-adv-post-check -n helm-adv` if a failed Job still exists. Hooks can have separate lifecycle from normal release resources. Do not use hooks to perform irreversible operations in a lab.

**తెలుగు:** Subchart అంటే main chart లో ఇంకో chart. Hook అంటే install/upgrade/test వంటి lifecycle event సమయంలో పని చేసే resource.

## 4. Config change and rolling update
```bash
helm upgrade web-adv . -n helm-adv -f values-features.yaml --set-string config.message="Updated page" --wait --timeout 5m
kubectl rollout status deployment/web-adv -n helm-adv
helm history web-adv -n helm-adv
```
A checksum in Pod template annotations changes when ConfigMap YAML changes; that triggers replacement pods. Note that `--set-string` preserves the message as a string. Reapply all desired overrides each upgrade.

## 5. HPA (optional)
The HPA uses metrics to scale replica count. A running Metrics API is needed for actual CPU-driven scaling.
```bash
kubectl top pods -n helm-adv
helm template web-adv . -n helm-adv -f values-hpa.yaml
```
If kubectl top succeeds, you may install this optional feature:
```bash
helm upgrade web-adv . -n helm-adv -f values-features.yaml -f values-hpa.yaml --wait --timeout 5m
kubectl get hpa -n helm-adv
```
When autoscaling is enabled, the Deployment template omits replicas so Helm does not keep resetting the HPA target. The first transition may briefly reset replica count while the controller reconciles. Requests are needed for CPU utilization. A missing Metrics API produces unknown metrics, not proof that the chart is broken.

## 6. Ingress (render-only by default)
```bash
helm template web-adv . -n helm-adv -f values-ingress.yaml
kubectl get ingressclass
```
Ingress needs a matching installed controller and hostname resolution. Do not enable it on a bare lab unless you have those prerequisites. The example hostname is intentionally reserved for testing.

## 7. Packaging and CI
```bash
mkdir -p ../../dist
helm package . --destination ../../dist
helm show chart ../../dist/web-platform-0.1.0.tgz
```
The tgz contains chart files, including the bundled dependency. Chart version 0.1.0 is separate from the application tag.
To install a package into a new lab namespace, use `helm install packaged ../../dist/web-platform-0.1.0.tgz -n helm-package --create-namespace`. Uninstall it when finished.
OCI distribution (optional): authenticate to your authorized registry, then `helm push ../../dist/web-platform-0.1.0.tgz oci://YOUR-REGISTRY/YOUR-PATH`. Substitute your real repository; a registry and permissions are required. No credentials needed for local packaging.
The repository validation script lints and renders all lab variants. In CI, run it on pull requests using an approved Helm installation; deploy only after review. For GitOps with Argo CD, chart and environment values are tracked in Git; Argo CD typically renders Helm templates and manages resource synchronization rather than creating a standard Helm CLI release.

## 8. Operational notes
Production also needs RBAC, image provenance/digests, secret management, availability and disruption planning, NetworkPolicy, probes, monitoring, resource sizing and hardened images. This NGINX demo is not a full restricted Pod Security configuration. Use --wait and appropriate timeouts, review manifests before deployment, and never assume rollback reverses data changes.

## Cleanup
```bash
helm uninstall web-adv -n helm-adv
# Optional if package lab was installed:
# helm uninstall packaged -n helm-package
```
If a failed test pod remains, check its name and remove only that lab pod with `kubectl delete pod web-adv-test -n helm-adv --ignore-not-found`.

## Assignment
1. Explain why schema validation is not runtime validation.
2. Disable worker and hooks in a fresh render. Which objects disappear?
3. Explain why HPA and Helm should not both continually set replicas.
4. Package the chart and inspect its metadata.
