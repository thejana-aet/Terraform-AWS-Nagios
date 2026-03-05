variable "project" {
  description = "Project name used in resource naming"
  type        = string
}

variable "role" {
  description = "Role label for this instance — used in naming (e.g. nagios-server, monitored-node)"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "key_name" {
  description = "Name of the existing EC2 key pair"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID to launch the instance into"
  type        = string
}

variable "security_group_ids" {
  description = "List of security group IDs to attach"
  type        = list(string)
}

variable "root_volume_size" {
  description = "Root EBS volume size in GB"
  type        = number
  default     = 10
}

variable "userdata" {
  description = "Rendered userdata script to pass to the instance"
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}