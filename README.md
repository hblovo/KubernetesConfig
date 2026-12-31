# Todo delivery

Argo CD reads staging from main and production from the production branch. Review base changes separately before merging them into production. The source workflow writes only the selected overlay.

Argo CD reads this public repository without a Git credential. Publish images and grant the cluster GHCR pull access. Provide postgres-secret (POSTGRES_PASSWORD) in both namespaces. Production also needs broadcaster-secret (WEBHOOK_URL) and storage-sa-key (key.json). Configure the bucket in production/backup-cronjob.yaml.

Preview with kubectl kustomize staging and kubectl kustomize production on their respective branches. Bootstrap with kubectl apply -f argocd after installing Argo CD and preparing credentials.

## Local k3d verification

Use a dedicated k3d cluster with Traefik, Argo CD in argocd, the three namespaces (exercises, staging, production) and their PostgreSQL secrets. Deploy Ping-pong and Greeter in exercises before testing Log Output. Provide a local HTTP receiver for WEBHOOK_URL in the production lab. Do not copy real production credentials into a test cluster.

From this repository root, run:

```bash
bash local/k3d.sh /path/to/KubernetesSubmissions
kubectl -n argocd get applications
kubectl -n kube-system port-forward svc/traefik 18991:80
```

In a second terminal:

```bash
curl -fsS -H 'Host: log.localhost' http://127.0.0.1:18991/pingpong
curl -fsS -H 'Host: log.localhost' http://127.0.0.1:18991/
for env in staging production; do
  curl -fsS -H "Host: $env.localhost" http://127.0.0.1:18991/todos
done
```

The script applies the Git-backed Applications with local Kustomize patches. It gives each Todo Ingress its own host and replaces the GKE-only Gateway and HTTPRoute with a local Traefik Ingress. The lab Ingress is applied by the script. Argo CD still manages the workloads and both Todo Ingresses. Use the original Application manifests for GKE.
