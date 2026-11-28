# ==============================================================================
# SubTrack Terraform Outputs
# ==============================================================================

output "deployment_url" {
  description = "Primary live Application Load Balancer URL for SubTrack"
  value       = "http://${aws_lb.subtrack_alb.dns_name}"
}

output "server_public_ip" {
  description = "Public IP address of the EC2 Container Host"
  value       = aws_instance.subtrack_server.public_ip
}

output "api_gateway_direct_url" {
  description = "Direct Spring Cloud API Gateway URL"
  value       = "http://${aws_instance.subtrack_server.public_ip}:8080"
}

output "eureka_dashboard_url" {
  description = "Netflix Eureka Service Discovery Dashboard URL"
  value       = "http://${aws_instance.subtrack_server.public_ip}:8761"
}

output "ssh_login_command" {
  description = "SSH Command to connect to the SubTrack production host"
  value       = "ssh -i <your-key.pem> ubuntu@${aws_instance.subtrack_server.public_ip}"
}
