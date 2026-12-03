output "instance_ids" {
  description = "Application EC2 instance IDs."
  value       = { for name, instance in aws_instance.app : name => instance.id }
}

output "private_ips" {
  description = "Private IP addresses of application instances."
  value       = { for name, instance in aws_instance.app : name => instance.private_ip }
}

output "iam_role_arn" {
  description = "IAM role ARN used by application instances."
  value       = aws_iam_role.ec2_ssm.arn
}

output "ami_id" {
  description = "Amazon Linux 2023 AMI ID used by the instances."
  value       = data.aws_ssm_parameter.al2023_ami.value
}