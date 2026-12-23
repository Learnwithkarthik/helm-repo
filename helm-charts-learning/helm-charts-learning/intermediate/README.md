# Intermediate — write reusable templates
Start from repository root. This chart builds on the beginner concept, but it is a separate release and namespace.

## 1. Read the files and preview
```bash
cd intermediate/web-chart
helm lint .
helm template web-int . -n helm-int
```
| Concept | Where to look | Meaning |
|---|---|---|
| define/include | templates/_helpers.tpl | Reuse a named snippet, like calling a function |
| if/end | configmap.yaml, service.yaml | Create a resource or field only when a condition is true |
| range | deployment.yaml | Repeat output for every entry in a map |
| quote | deployment.yaml | Preserve strings in YAML |
| pipe (|) | deployment.yaml | Send output of one function into another |
| toYaml + nindent | resources | Convert an object to YAML and indent correctly |
| . and $ | helpers, checksum | Current context and root context; range can change dot |
| {{- | templates | Trim whitespace before the action; be careful with line breaks |

**తెలుగు:** if అంటే condition నిజమైతే మాత్రమే YAML generate అవుతుంది. range ద్వారా ప్రతి key/value కోసం output repeat అవుతుంది.

## 2. Deploy with a ConfigMap (a file holding non-secret config)
```bash
helm install web-int . -n helm-int --create-namespace --wait --timeout 5m
kubectl get deployment,pods,configmap,svc -n helm-int
kubectl port-forward -n helm-int svc/web-int 8081:80
```
In a second terminal run `curl http://localhost:8081`. Expected: HTML contains "Welcome to intermediate Helm!". Stop with Ctrl+C in the first terminal.
ConfigMap supplies index.html mounted as a directory. Environment variables are teaching examples; NGINX does not use APP_ENV to change its page. The config checksum annotation triggers a new rollout when the page changes.

## 3. Loops and configuration
```bash
helm template web-int . -n helm-int -f values-staging.yaml
helm upgrade web-int . -n helm-int -f values-staging.yaml --wait --timeout 5m
kubectl get deployment web-int -n helm-int
```
Expected: 3 replicas and a new page message. This is an example of updating the existing intermediate release, not a separate staging namespace.

## 4. Optional features and NodePort
```bash
helm template web-minimal . -n helm-int -f values-minimal.yaml
helm template web-int . -n helm-int -f values-nodeport.yaml
helm upgrade web-int . -n helm-int -f values-staging.yaml -f values-nodeport.yaml --wait --timeout 5m
kubectl get svc web-int -n helm-int
```
Expected: the minimal preview has no ConfigMap or config mounts; the default environment keys are removed by explicitly overriding them with null. An empty map alone would not remove inherited keys. NodePort is allocated automatically because nodePort is null. The Service output shows the node port after the colon. Use `kubectl get nodes -o wide` and curl a reachable node IP and port (or use iximiuz port forwarding). NodePort is cluster-wide and can collide if manually fixed.

## 5. Optional Secret reference (dummy value only)
A Secret is intended for sensitive input. Do not commit credentials to Git or pass real secrets via command-line flags. For this disposable lab only:
```bash
kubectl create secret generic demo-token -n helm-int --from-literal=token=not-a-real-secret
helm upgrade web-int . -n helm-int -f values-staging.yaml -f values-nodeport.yaml --set existingSecret=demo-token --wait --timeout 5m
kubectl describe deployment web-int -n helm-int
```
Look for DEMO_TOKEN referencing demo-token. No actual token is needed by NGINX; this demonstrates wiring. Kubernetes Secrets are not automatically encrypted at rest on every cluster; production needs encryption and access controls.

## 6. Probes and resources
Readiness controls whether a pod is ready for traffic; liveness can restart an unhealthy container. Requests help scheduling; limits cap resources. The chart has modest values for the lab. Do not blindly copy them into production.

## Cleanup
```bash
helm uninstall web-int -n helm-int
# if you created the demo secret:
kubectl delete secret demo-token -n helm-int --ignore-not-found
```

## Assignment
- Add another key to env and predict the generated YAML.
- Change config.message and observe new pods after an upgrade.
- Render with config.enabled=false and explain the missing ConfigMap and mounts.
- Explain why a Service selector and pod labels must match.
