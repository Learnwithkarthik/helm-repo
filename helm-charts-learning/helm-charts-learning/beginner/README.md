# Beginner — your first Helm chart
Goal: run the same application in three environments, then update and roll back DEV. Start from the repository root.

## 1. Without Helm
```bash
kubectl create namespace helm-manual
kubectl apply -f beginner/01-normal-yaml/ -n helm-manual
kubectl rollout status deployment/web-manual -n helm-manual --timeout=120s
kubectl get pods,svc -n helm-manual
```
Expected: 2 Running pods and one Service. The Service connects to pods whose label is app=web-manual. This is ordinary YAML; no Helm expressions.

Why Helm? If DEV needs 2 pods, STAGING 3 and PROD 5, hardcoded YAML duplicates configuration. Instead make one template and override values.

## 2. Open the chart
```bash
cd beginner/02-first-chart
ls -R
```
Study Chart.yaml (package metadata), values.yaml (input defaults), and templates/deployment.yaml (instructions for Kubernetes). Service template exposes the app inside the cluster. Read Deployment first, then Service.

| Normal YAML | Helm expression |
|---|---|
| name: myapp | `{{ .Release.Name }}` |
| replicas: 2 | `{{ .Values.replicas }}` |
| image: nginx:1.28 | `"{{ .Values.image.repository }}:{{ .Values.image.tag }}"` |
| containerPort: 80 | `{{ .Values.containerPort }}` |

Double braces tell Helm to evaluate an expression. Dot is the current context; Values and Release are built-in objects. replicas is your own key, matched to values.yaml. In a terminal command a standalone dot means the current directory, not the template context.
.release is not valid in place of .Release (case matters).

We use a stable release label as the actual selector. The extra app label is configurable and does not control pod selection. This is safer than using an environment name alone. Selectors cannot normally be changed after Deployment creation.
`| quote` wraps a string in quotes to keep the rendered YAML type correct.

## 3. Check, preview, deploy, verify
```bash
helm lint .
helm template myapp-dev . -n dev
helm install myapp-dev . -n dev --create-namespace --wait --timeout 5m
helm list -n dev
kubectl get pods -n dev -l app.kubernetes.io/instance=myapp-dev
kubectl get deployment,svc -n dev
```
Expected: lint reports zero failed charts; rendered YAML has no unresolved template expressions; Helm revision 1 is deployed; Deployment has 2 ready replicas. Next, inspect and access the Service:
```bash
kubectl get svc myapp-dev -n dev
kubectl port-forward -n dev svc/myapp-dev 8080:80
```
Keep that terminal open. In another terminal run `curl http://localhost:8080`. Stop port-forward with Ctrl+C. If using the iximiuz browser, use its port forwarding UI if needed.

## 4. Same chart, different environments
```bash
helm lint . -f values-staging.yaml
helm template myapp-staging . -n staging -f values-staging.yaml
helm install myapp-staging . -n staging --create-namespace -f values-staging.yaml --wait --timeout 5m
kubectl get deployment myapp-staging -n staging
```
Expected: 3 replicas. The staging file overrides only replicas and appLabel; all other defaults are merged from values.yaml. PROD (optional, 5 more pods):
```bash
helm install myapp-prod . -n prod --create-namespace -f values-prod.yaml --wait --timeout 5m
kubectl get deployment myapp-prod -n prod
```
Each environment is a separate Helm release. If your lab quota is small, skip PROD.
**తెలుగు:** Template ఒక్కటే, values వేరు. -f ద్వారా custom values file ఇస్తాం.

## 5. Upgrade DEV from 2 to 5
```bash
helm upgrade myapp-dev . -n dev --set replicas=5 --wait --timeout 5m
kubectl get deployment myapp-dev -n dev
helm history myapp-dev -n dev
```
Expected: 5/5 ready, revision 2. `--set` changes installed configuration, not the file. Alternatively edit values.yaml to replicas: 5 and upgrade without --set; do not do both exercises in the same sequence if you want the revision examples to match.

## 6. Roll back
```bash
helm rollback myapp-dev 1 -n dev --wait --timeout 5m
kubectl get deployment myapp-dev -n dev
helm history myapp-dev -n dev
helm get values myapp-dev -n dev --all
```
Expected: 2 replicas, revision 3. Revision 1 is restored as a new revision, not deleted. Rollback does not rewrite local values files or reverse changes in external databases.

## 7. Clean up
Only run for releases created in this lab:
```bash
helm uninstall myapp-dev -n dev
helm uninstall myapp-staging -n staging
# Only if you installed PROD:
# helm uninstall myapp-prod -n prod
kubectl delete -f ../01-normal-yaml/ -n helm-manual
```
The namespaces remain. Do not delete shared namespaces.

## Practice without copying
1. Add a values-qa.yaml containing replicas: 1 and appLabel: qa.
2. Render it with helm template. Which lines change?
3. Where does .Release.Name come from? Why is .Values.replicas different?
4. Explain why kubectl apply cannot directly process Helm expressions.
