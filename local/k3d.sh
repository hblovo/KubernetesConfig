#!/usr/bin/env bash
set -euo pipefail
source_repo=$(cd "${1:?Pass the path to KubernetesSubmissions}" && pwd)
cd "$(dirname "$0")"
[[ $(kubectl config current-context) == k3d-* ]] || { echo "Select a k3d context first" >&2; exit 1; }

# Keep the environment-specific Git revisions and use distinct Traefik hosts.
for env in staging production; do
  kubectl patch --local -f "../argocd/$env.yaml" --type=merge -o yaml -p "
spec:
  source:
    kustomize:
      patches:
        - target:
            kind: Ingress
            name: todo-app-ingress
          patch: |
            - op: add
              path: /spec/rules/0/host
              value: $env.localhost
" | kubectl apply -f -
done

# The GKE Gateway class is unavailable on k3d. Use the local Ingress instead.
kubectl patch --local -f "$source_repo/log_output/argocd-application.yaml" --type=merge -o yaml -p '
spec:
  source:
    kustomize:
      patches:
        - patch: |
            $patch: delete
            apiVersion: gateway.networking.k8s.io/v1
            kind: Gateway
            metadata:
              name: exercises-gateway
              namespace: exercises
        - patch: |
            $patch: delete
            apiVersion: gateway.networking.k8s.io/v1
            kind: HTTPRoute
            metadata:
              name: exercises-route
              namespace: exercises
' | kubectl apply -f -
kubectl apply -f local-ingress.yaml
