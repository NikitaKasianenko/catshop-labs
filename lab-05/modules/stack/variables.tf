variable "name" {
  description = "The environment's name; every container, network and volume is prefixed with it."
  type        = string
}

variable "image" {
  description = "The application image, by digest."
  type        = string

  validation {
    condition     = can(regex("^[^@]+@sha256:[0-9a-f]{64}$", var.image))
    error_message = "image must be pinned as <repository>@sha256:<64 hex characters>, never by tag."
  }
}

variable "replicas" {
  description = "How many copies of the application run behind this environment's proxy."
  type        = number
  default     = 2
}

variable "db_password" {
  description = "Password of this environment's own Postgres."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.db_password) >= 12
    error_message = "db_password is empty or too short: is DB_PASSWORD set on this GitHub Environment?"
  }
}

variable "app_secret" {
  description = "The application's secret for this environment."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.app_secret) >= 12
    error_message = "app_secret is empty or too short: is APP_SECRET set on this GitHub Environment?"
  }
}

variable "cat_greeting" {
  description = "The greeting /cats answers with."
  type        = string

  validation {
    condition     = var.cat_greeting != ""
    error_message = "cat_greeting is empty: is CAT_GREETING set on this GitHub Environment?"
  }
}

variable "log_level" {
  description = "LOG_LEVEL of the application."
  type        = string
  default     = "info"
}

variable "cats_per_page" {
  description = "How many cats one page of /cats holds."
  type        = number
  default     = 3
}

variable "edge_network" {
  description = "Network owned by the edge root; only this environment's proxy joins it."
  type        = string
  default     = "catshop-edge"
}
