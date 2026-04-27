output "server_ipv4" {
  description = "Public IPv4 address."
  value       = local.public_ipv4
}

output "site_url" {
  description = "HTTP URL for the onepager."
  value       = var.domain_name != "" ? "http://${var.domain_name}" : (local.public_ipv4 != "" ? "http://${local.public_ipv4}" : "IP address is not available yet; run terraform refresh or terraform apply again.")
}

output "ssh_command" {
  description = "SSH command for the server."
  value       = local.public_ipv4 != "" ? "ssh root@${local.public_ipv4}" : "IP address is not available yet; run terraform refresh or terraform apply again."
}
