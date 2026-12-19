variable "docker_host" {
  description = "Docker engine the provider talks to."
  type        = string
}

variable "image" {
  description = "The image to deploy, by digest; the workflow's resolve job decides it."
  type        = string
}

variable "db_password" {
  description = "From the DB_PASSWORD secret of this GitHub Environment."
  type        = string
  sensitive   = true
}

variable "app_secret" {
  description = "From the APP_SECRET secret of this GitHub Environment."
  type        = string
  sensitive   = true
}

variable "cat_greeting" {
  description = "From the CAT_GREETING variable of this GitHub Environment."
  type        = string
}
