# Command cheat sheet
Run chart commands from the directory containing Chart.yaml. Replace names and namespaces with the ones used in your lab.

| Task | Command |
|---|---|
| Version | helm version |
| Scaffold (optional) | helm create mychart |
| Check | helm lint . |
| Preview | helm template myapp-dev . -n dev |
| Custom values | helm template myapp-stage . -n staging -f values-staging.yaml |
| Install | helm install myapp-dev . -n dev --create-namespace |
| Inspect release | helm status myapp-dev -n dev |
| List all | helm list -A |
| Actual values (including defaults) | helm get values myapp-dev -n dev --all |
| Stored manifest | helm get manifest myapp-dev -n dev |
| Upgrade | helm upgrade myapp-dev . -n dev --set replicas=5 |
| Install-or-update | helm upgrade --install myapp-dev . -n dev --create-namespace |
| History | helm history myapp-dev -n dev |
| Rollback | helm rollback myapp-dev 1 -n dev |
| Test (if chart provides test hook) | helm test myapp-dev -n dev |
| Uninstall | helm uninstall myapp-dev -n dev |
| Package | helm package . |

Namespace selection (-n) does not create the namespace. --create-namespace is for installs, including upgrade --install when installing.
Values precedence for a fresh install: chart defaults → -f files in order → --set overrides; rightmost duplicate wins within the same input category. Upgrade behavior also depends on reuse/reset options, so explicitly provide desired values.
Helm chart names, release names and Kubernetes resource names are related by templates, not automatically identical.
