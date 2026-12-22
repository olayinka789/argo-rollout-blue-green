# Argo Rollouts Blue-Green Demo

A minimal non-root Nginx container image and Argo Rollouts blue-green manifest.

## Build Blue (`v1`) and Green (`v2`) Images

Each version has its own HTML file under `app/`:
- `app/blue.html` — served when built with `--build-arg APP_COLOR=blue`
- `app/green.html` — served when built with `--build-arg APP_COLOR=green`

Edit either file directly, then rebuild the image for that version:

```bash
# Blue (initial active version)
docker build \
  --build-arg APP_VERSION=v1 \
  --build-arg APP_COLOR=blue \
  -t ghcr.io/olayinka789/argo-rollout:blue .

# Green (new preview version)
docker build \
  --build-arg APP_VERSION=v2 \
  --build-arg APP_COLOR=green \
  -t ghcr.io/olayinka789/argo-rollout:green .
```

Push both images to your container registry (or load them into your local cluster, e.g., `kind load docker-image`).

## Deploy and Run a Blue-Green Rollout

Prerequisite: [Argo Rollouts controller](https://argo-rollouts.readthedocs.io/en/stable/installation/) installed in the cluster.

```bash
# Deploy the Rollout, active Service, and preview Service
kubectl apply -f k8s/blue-green-rollout.yaml

# Watch the rollout status
kubectl argo rollouts get rollout blue-green --watch
```

Trigger a rollout to `v2` (green):

```bash
kubectl argo rollouts set image blue-green \
  web=ghcr.io/olayinka789/argo-rollout:green
```

Because `autoPromotionEnabled: false`, new pods serve only on `blue-green-preview` until you promote:

```bash
# Test the preview service
kubectl port-forward svc/blue-green-preview 8081:80
curl http://localhost:8081/version

# Promote green to active (or abort to roll back)
kubectl argo rollouts promote blue-green
# kubectl argo rollouts abort blue-green
```

Endpoints served by the container on port `8080`:
- `/` — serves `app/blue.html` or `app/green.html` (chosen via `APP_COLOR` build arg)
- `/version` — JSON payload (`{"version":"v1","color":"blue"}`)
- `/healthz` — liveness/readiness health check (`200 ok`)
