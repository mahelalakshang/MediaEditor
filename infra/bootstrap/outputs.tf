output "state_bucket" {
  description = "GitHub variable TF_STATE_BUCKET"
  value       = aws_s3_bucket.state.id
}

output "deploy_role_arn" {
  description = "GitHub variable AWS_DEPLOY_ROLE_ARN"
  value       = aws_iam_role.deploy.arn
}

output "infra_role_arn" {
  description = "GitHub variable AWS_INFRA_ROLE_ARN"
  value       = aws_iam_role.infra.arn
}

output "elastic_ip" {
  description = "Public address of the app (stable across destroy/recreate)"
  value       = aws_eip.app.public_ip
}

output "ecr_registry" {
  value = "${local.account_id}.dkr.ecr.${var.region}.amazonaws.com"
}
