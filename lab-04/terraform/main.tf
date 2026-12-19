terraform {
  required_version = ">= 1.9.0, < 2.0.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "3.9.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "3.6.3"
    }
  }
}

provider "docker" {
  host = var.docker_host
}

resource "docker_network" "shop" {
  name = "catshop-net"
}

resource "docker_volume" "pgdata" {
  name = "catshop-pgdata"
}

resource "random_password" "db" {
  length  = 24
  special = false
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_container" "db" {
  name    = "catshop-db"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_DB=shop",
    "POSTGRES_USER=shop",
    "POSTGRES_PASSWORD=${random_password.db.result}",
  ]

  networks_advanced {
    name = docker_network.shop.name
  }

  volumes {
    volume_name    = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }
}

resource "docker_container" "web" {
  count = var.web_count

  name     = "catshop-web-${count.index}"
  hostname = "web-${count.index}"
  image    = docker_image.nginx.image_id
  restart  = "unless-stopped"

  networks_advanced {
    name = docker_network.shop.name
  }

  upload {
    file    = "/etc/nginx/conf.d/default.conf"
    content = file("${path.module}/web.conf")
  }
}

locals {
  proxy_conf = templatefile("${path.module}/nginx.conf.tftpl", {
    backends = docker_container.web[*].name
  })
}

resource "docker_container" "proxy" {
  name    = "catshop-proxy"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  networks_advanced {
    name = docker_network.shop.name
  }

  ports {
    internal = 80
    external = var.port
    ip       = var.bind_ip
  }

  upload {
    file    = "/etc/nginx/conf.d/default.conf"
    content = local.proxy_conf
  }
}
