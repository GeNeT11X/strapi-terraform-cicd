output "instance_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.strapi_instance.public_ip
}

output "instance_public_dns" {
  description = "Public DNS name of the EC2 instance"
  value       = aws_instance.strapi_instance.public_dns
}

output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.strapi_instance.id
}

output "security_group_id" {
  description = "ID of the security group"
  value       = aws_security_group.strapi_sg.id
}
