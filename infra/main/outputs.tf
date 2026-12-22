output "instance_id" {
  value = aws_instance.app.id
}

output "app_url" {
  value = "http://${data.aws_eip.app.public_ip}"
}

output "shell" {
  description = "Open a shell on the server (needs the AWS Session Manager plugin)"
  value       = "aws ssm start-session --target ${aws_instance.app.id} --region ${var.region}"
}
