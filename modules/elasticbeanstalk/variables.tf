variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID from vpc module"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs from vpc module"
  type        = list(string)
}

variable "eb_security_group_id" {
  description = "EB security group ID from vpc module"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "db_endpoint" {
  description = "RDS endpoint from rds module"
  type        = string
}

variable "db_port" {
  description = "RDS port from rds module"
  type        = number
}

variable "db_name" {
  description = "Database name from rds module"
  type        = string
}

variable "db_username" {
  description = "Database username"
  type        = string
}

variable "db_password" {
  description = "Database password"
  type        = string
  sensitive   = true
}

