variable "region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Project name used in resource naming"
  type        = string
  default     = "nagios"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "availability_zone" {
  description = "Availability zone for the subnet"
  type        = string
  default     = "us-east-1a"
}

variable "nagios_instance_type" {
  description = "EC2 instance type for the Nagios server"
  type        = string
  default     = "t3.medium"
}

variable "monitored_instance_type" {
  description = "EC2 instance type for the Jenkins instance"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Name of the existing EC2 key pair"
  type        = string
  default     = "aws_key_test"
}

variable "nagios_admin_password" {
  description = "Password for the Nagios web UI nagiosadmin user"
  type        = string
  sensitive   = true
  default     = "admin123"
}

variable "nagios_version" {
  description = "Nagios Core version to install"
  type        = string
  default     = "4.4.14"
}

variable "plugins_version" {
  description = "Nagios plugins version to install"
  type        = string
  default     = "2.4.6"
}

variable "nagios_root_volume_size" {
  description = "Root EBS volume size in GB for the Nagios server"
  type        = number
  default     = 20
}

variable "monitored_root_volume_size" {
  description = "Root EBS volume size in GB for the Jenkins instance"
  type        = number
  default     = 20
}

variable "ssh_allowed_cidrs" {
  description = "CIDRs allowed to SSH to instances"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "http_allowed_cidrs" {
  description = "CIDRs allowed to reach web UIs"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default = {
    ManagedBy = "terraform"
    OS        = "AmazonLinux2"
  }
}