# Deployment

Push to `main` and it deploys:

1. `.github/workflows/build.yaml` builds a native arm64 image (the cluster node
   is arm64) and pushes it to `ghcr.io/wiji1/portfolio`, tagged with the full
   commit SHA among others. Pull requests only build.
2. `argocd-image-updater` (namespace `argocd`) polls GHCR every 2 minutes, picks
   the newest full-SHA tag, and sets the `image.tag` helm parameter on the
   `portfolio` Argo CD Application.
3. Argo CD syncs `helm/portfolio` from `main`, so chart changes deploy too.

Cluster: kube context `oracle`, namespace `portfolio`.

## One-time setup (already done)

- `portfolio-db` Secret in `portfolio` (keys `DB_USER`, `DB_PASSWORD`). The
  chart references it via `database.existingSecret` and renders no Secret.
- `helm install argocd-image-updater argo/argocd-image-updater -n argocd`
- `kubectl apply -f deploy/argocd/application.yaml -f deploy/argocd/image-updater.yaml`

## Useful commands

```sh
kubectl --context oracle -n argocd get application portfolio
kubectl --context oracle -n argocd logs deploy/argocd-image-updater-controller --tail=50
kubectl --context oracle -n portfolio rollout status deploy/portfolio
```

Rollback: revert the commit and push; a new image is built from the reverted
tree and rolled out the same way.
