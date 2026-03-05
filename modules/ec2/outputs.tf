output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.this.id
}

output "public_ip" {
  description = "Public IP (only set if instance is in a public subnet)"
  value       = aws_instance.this.public_ip
}

output "private_ip" {
  description = "Private IP of the instance"
  value       = aws_instance.this.private_ip
}

output "ami_id" {
  description = "AMI ID resolved and used for this instance"
  value       = aws_instance.this.ami
}