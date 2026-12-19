variable "docker_host" {
  description = "Docker engine the provider talks to. The course workflow sets TF_VAR_docker_host to an ssh:// URL."
  type        = string
}

variable "port" {
  description = "Host port the proxy publishes on. Set by the workflow as TF_VAR_port."
  type        = number
  default     = 8080
}

variable "bind_ip" {
  description = "Host address the proxy port is bound to. Set by the workflow as TF_VAR_bind_ip."
  type        = string
  default     = "127.0.0.1"
}

variable "public_url" {
  description = "Where the stack answers from outside. Set by the workflow as TF_VAR_public_url; empty means the local port."
  type        = string
  default     = ""
}

variable "web_count" {
  description = "How many web copies sit behind the proxy."
  type        = number
  default     = 3

  validation {
    condition     = var.web_count >= 1 && var.web_count <= 3
    error_message = "web_count must be 1 to 3 — the course server gives each student 512 MB."
  }
}
