output "nagios_server_sg_id" {
  value = aws_security_group.nagios_server.id
}

output "monitored_instance_sg_id" {
  value = aws_security_group.monitored_instance.id
}