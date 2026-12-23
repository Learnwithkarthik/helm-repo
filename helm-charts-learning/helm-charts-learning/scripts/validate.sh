#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
command -v helm >/dev/null || { echo 'Helm is required; install it in your lab first.' >&2; exit 1; }
check() {
  local chart="$1"
  shift
  helm lint "$chart" "$@"
  helm template validation "$chart" -n helm-validation "$@" >/dev/null
}
b=beginner/02-first-chart
i=intermediate/web-chart
a=advanced/platform-chart
check "$b"
check "$b" -f "$b/values-staging.yaml"
check "$b" -f "$b/values-prod.yaml"
check "$i"
check "$i" -f "$i/values-staging.yaml" -f "$i/values-nodeport.yaml"
check "$i" -f "$i/values-minimal.yaml" --set existingSecret=demo-token
check "$a"
check "$a" -f "$a/values-features.yaml" -f "$a/values-hpa.yaml" -f "$a/values-ingress.yaml"
if helm template validation "$a" --set replicas=wrong >/dev/null 2>&1; then
  echo 'ERROR: Invalid schema input unexpectedly passed' >&2
  exit 1
fi
echo 'All chart lint/render checks passed; no cluster resources were created.'
