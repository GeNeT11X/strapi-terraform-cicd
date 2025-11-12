variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "ap-south-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "Name of the AWS key pair to use for EC2 instance"
  type        = string
  default="harsh-keypair"
  # You need to replace this with your actual key pair name
  # Example: "my-key-pair"
}
