output "instance_id" {
  value = aws_instance.observability.id
}

output "public_ip" {
  value = aws_instance.observability.public_ip
}