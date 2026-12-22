# Deploying to AWS (k3s on one EC2 instance)

Region `ap-southeast-2`, one `t3.large`, k3s, images in ECR, deploys from GitHub Actions.

```
infra/bootstrap   persistent: S3 (state), ECR, Elastic IP, GitHub OIDC roles
infra/main        disposable: EC2 + firewall + instance role   <- apply / destroy
k8s/              Kubernetes manifests (kustomize)
.github/workflows ci.yml, deploy.yml, infra.yml
```

## One-time setup (about 10 minutes)

Needs: Terraform >= 1.10 and the AWS CLI on your PC.

1. **Credentials, in the same terminal** (never commit them):
   ```powershell
   $env:AWS_ACCESS_KEY_ID="..."; $env:AWS_SECRET_ACCESS_KEY="..."; $env:AWS_DEFAULT_REGION="ap-southeast-2"
   aws sts get-caller-identity     # sanity check
   ```
2. **Create the persistent stack:**
   ```powershell
   cd infra/bootstrap
   terraform init
   terraform apply
   ```
   If it fails because the GitHub OIDC provider already exists in the account, re-run with
   `-var create_oidc_provider=false`.
   Keep `infra/bootstrap/terraform.tfstate` safe (it is git-ignored, so it is only on your PC).
3. **Tell GitHub** (repo Settings > Secrets and variables > Actions > *Variables*), using the outputs:

   | Variable | Value |
   |---|---|
   | `TF_STATE_BUCKET` | `state_bucket` output |
   | `AWS_DEPLOY_ROLE_ARN` | `deploy_role_arn` output |
   | `AWS_INFRA_ROLE_ARN` | `infra_role_arn` output |
   | `ALLOWED_CIDRS` (optional) | e.g. `["203.0.113.7/32"]` to lock the app to your IP |

   Also create an **Environment** named `infra` (Settings > Environments). Optionally add yourself as a
   required reviewer so apply/destroy need an approval click.
4. **Create the server:** Actions > **infra** > Run workflow > `action = apply`.
   It creates the server, then starts the **deploy** workflow, which builds the images
   (the first Rust build takes a while) and rolls them out.
5. Open `http://<elastic_ip>` (the `elastic_ip` output of step 2).

## Day to day

* `git push` to `main` -> **deploy** builds and rolls out automatically.
* Shell on the server (no SSH): `aws ssm start-session --target <instance_id>`, then
  `sudo kubectl -n media-pipeline get pods` (`sudo k3s kubectl ...` also works).
* Logs: `sudo kubectl -n media-pipeline logs deploy/media-worker`.

## Destroy and recreate

* **Destroy the server:** Actions > **infra** > `action = destroy`, confirm = `destroy`.
  (Or `terraform destroy` in `infra/main`, after `terraform init -backend-config="bucket=<TF_STATE_BUCKET>"`.)
* **Recreate:** Actions > **infra** > `action = apply`. Nothing else to configure:
  ECR images, the Elastic IP, the state bucket and the GitHub roles survived.
* **Lost on destroy:** the SQLite database and uploaded files (they live on the server's disk).
  Kafka is ephemeral by design.
* **Full teardown** (stop all costs): destroy `infra/main`, then `terraform destroy` in `infra/bootstrap`
  (the state bucket has `prevent_destroy`; empty it and remove that lifecycle block first).

## Cost (Sydney, approx.)

t3.large ~US$77/month if left running 24/7 + ~US$3.65 for the IPv4 address + ~US$3 for the disk.
Destroy it when you are not using it; ECR + S3 + the Elastic IP cost a few dollars a month.

## Notes

* No domain: the app is plain HTTP on the Elastic IP. There is no login in the app itself,
  so consider setting `ALLOWED_CIDRS` to your own IP.
* The pull secret for ECR is refreshed every 6 hours by a systemd timer on the server.
* Kafka heap is capped at 512 MB; ffmpeg runs inside media-worker (limit 1.5 GB).
* `cpu_credits` defaults to `standard` (throttles instead of billing extra when CPU credits run out).
