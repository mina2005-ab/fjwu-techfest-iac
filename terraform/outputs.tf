output "server_public_ips" {
  description = "Public IPs of the Tech Fest web servers"
  value       = aws_instance.web_servers[*].public_ip
}

output "load_balancer_dns" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.techfest_alb.dns_name
}
