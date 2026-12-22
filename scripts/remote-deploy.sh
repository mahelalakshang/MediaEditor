#!/bin/bash
# Runs ON THE SERVER (invoked through SSM by .github/workflows/deploy.yml).
# Usage: remote-deploy.sh <s3-uri-of-bundle.tgz> <registry> <image-tag>
set -euo pipefail
BUNDLE_URI="$1"; REGISTRY="$2"; TAG="$3"

export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
export PATH=$PATH:/usr/local/bin

# A freshly created server may still be running first-boot setup.
cloud-init status --wait || true
until kubectl get nodes 2>/dev/null | grep -q ' Ready'; do sleep 3; done

WORK=$(mktemp -d)
aws s3 cp "$BUNDLE_URI" "$WORK/bundle.tgz" --only-show-errors
tar xzf "$WORK/bundle.tgz" -C "$WORK"

# Fresh ECR token + namespace before the pods try to pull.
/usr/local/bin/refresh-ecr-secret.sh

cd "$WORK/k8s"
sed -i "s|__REGISTRY__|$REGISTRY|g; s|__TAG__|$TAG|g" ./*.yaml
kubectl apply -k .

for d in kafka core-service media-worker bff frontend; do
  kubectl -n media-pipeline rollout status "deploy/$d" --timeout=600s
done
kubectl -n media-pipeline get pods -o wide
rm -rf "$WORK"
