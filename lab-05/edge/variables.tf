variable "docker_host" {
  description = "Docker engine the provider talks to."
  type        = string
}

variable "port" {
  description = "The one host port this space was issued."
  type        = number
  default     = 8080
}

variable "bind_ip" {
  description = "Host address the port is bound to. Caddy is the only thing that faces the internet."
  type        = string
  default     = "127.0.0.1"
}

variable "public_url" {
  description = "Where the space answers from outside; empty means the local port."
  type        = string
  default     = ""
}

variable "environments" {
  description = "Path prefixes the front door routes, each to catshop-<name>-proxy."
  type        = list(string)
  default     = ["integration", "prod"]
}
