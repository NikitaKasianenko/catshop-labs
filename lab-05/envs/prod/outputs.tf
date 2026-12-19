output "config_hash" {
  description = "The configuration hash /ready reports for this environment."
  value       = module.stack.config_hash
}

output "copies" {
  description = "The application containers behind this environment's proxy."
  value       = module.stack.copies
}
