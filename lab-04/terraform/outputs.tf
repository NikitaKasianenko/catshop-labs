output "url" {
  description = "Where the stack answers."
  value       = var.public_url != "" ? trimsuffix(var.public_url, "/") : "http://${var.bind_ip}:${var.port}"
}

output "web_copies" {
  description = "The containers behind the proxy, in upstream order."
  value       = docker_container.web[*].name
}

output "proxy_conf" {
  description = "The rendered proxy configuration, as uploaded into the proxy container."
  value       = local.proxy_conf
}
