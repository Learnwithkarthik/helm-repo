# Troubleshooting — beginners
Don't panic. Read the error, identify the layer, fix the smallest thing, then rerun validation.

| Symptom | What to check |
|---|---|
| Chart.yaml file is missing | pwd, ls; enter the chart folder; capitalization matters |
| Empty Chart.yaml | cat Chart.yaml; ensure file isn't empty |
| YAML indentation error | helm template RELEASE . --debug; look near reported template line |
| nil pointer error | Check values key spelling, hierarchy and case |
| Namespace not found | Use -n NAME --create-namespace on install |
| Release name already in use | helm list -a -n NAME; use upgrade for an existing release |
| Helm list empty but pods running | They may have been created by kubectl or another controller |
| Invalid selector / immutable | Selector must match pod labels; changing existing selectors requires planning/recreation |
| ImagePullBackOff | kubectl describe pod POD -n NAME; check image, registry and networking |
| Pods Pending | kubectl describe pod POD -n NAME; inspect scheduling events and resources |
| Service has no endpoints | Check selector matches pod labels, and readiness |
| HPA unknown | Check Metrics API and CPU requests |
| Rollback did not edit local files | Helm restores stored release, not Git or local chart |

Useful commands (replace POD, RELEASE, NAME):
```bash
helm status RELEASE -n NAME
helm history RELEASE -n NAME
helm get manifest RELEASE -n NAME
kubectl get pods -n NAME --show-labels
kubectl describe pod POD -n NAME
kubectl logs POD -n NAME
kubectl get events -n NAME --sort-by=.metadata.creationTimestamp
```
Never delete a namespace or existing production resources just to clear an error. Check ownership first.
