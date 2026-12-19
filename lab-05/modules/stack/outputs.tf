# The same material app.py hashes for /ready, so a plan already shows whether
# two environments differ. nonsensitive: what leaves is a truncated hash.
output "config_hash" {
  description = "The hash /ready will report once this plan is applied."
  value = nonsensitive(substr(sha256(jsonencode({
    log_level     = var.log_level
    cat_greeting  = var.cat_greeting
    cats_per_page = var.cats_per_page
    app_secret    = substr(sha256(var.app_secret), 0, 12)
    database      = substr(sha256(local.database_url), 0, 12)
  })), 0, 16))
}

output "copies" {
  description = "The application containers behind the proxy."
  value       = docker_container.app[*].name
}
