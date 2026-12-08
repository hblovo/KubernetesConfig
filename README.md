# Todo delivery

Argo CD reads staging from main and production from the production branch. Review base changes separately before merging them into production. The source workflow writes only the selected overlay.

Register this private repository with Argo CD. Publish images and grant the cluster GHCR pull access. Provide postgres-secret (POSTGRES_PASSWORD) in both namespaces. Production also needs broadcaster-secret (WEBHOOK_URL) and storage-sa-key (key.json). Configure the bucket in production/backup-cronjob.yaml.

Preview with kubectl kustomize staging and kubectl kustomize production on their respective branches. Bootstrap with kubectl apply -f argocd after installing Argo CD and preparing credentials.
