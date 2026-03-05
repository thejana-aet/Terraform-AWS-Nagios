output "nagios_web_url" {
  description = "URL to access the Nagios web interface"
  value       = "http://${module.nagios_server.public_ip}/nagios"
}

output "nagios_server_public_ip" {
  description = "Public IP of the Nagios server"
  value       = module.nagios_server.public_ip
}

output "nagios_server_private_ip" {
  description = "Private IP of the Nagios server"
  value       = module.nagios_server.private_ip
}

output "monitored_instance_private_ip" {
  description = "Private IP of the monitored node"
  value       = module.monitored_instance.private_ip
}

output "monitored_instance_id" {
  description = "Instance ID of the monitored node"
  value       = module.monitored_instance.instance_id
}

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}