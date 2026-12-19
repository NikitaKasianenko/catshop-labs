terraform {
  required_providers {
    docker = {
      source = "kreuzwerker/docker"
    }
  }
}

locals {
  prefix       = "catshop-${var.name}"
  db_host      = "${local.prefix}-db"
  database_url = "postgresql://shop:${urlencode(var.db_password)}@${local.db_host}:5432/shop"
}

resource "docker_network" "env" {
  name = "${local.prefix}-net"
}

resource "docker_volume" "pgdata" {
  name = "${local.prefix}-pgdata"
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_image" "app" {
  name         = var.image
  keep_locally = true
}

resource "docker_container" "db" {
  name         = local.db_host
  image        = docker_image.postgres.image_id
  restart      = "unless-stopped"
  wait         = true
  wait_timeout = 90

  env = [
    "POSTGRES_DB=shop",
    "POSTGRES_USER=shop",
    "POSTGRES_PASSWORD_FILE=/run/secrets/db_password",
  ]

  networks_advanced {
    name = docker_network.env.name
  }

  volumes {
    volume_name    = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }

  upload {
    file    = "/run/secrets/db_password"
    content = var.db_password
  }

  # Over TCP: during first-time setup postgres listens on the socket only.
  healthcheck {
    test     = ["CMD-SHELL", "pg_isready -h 127.0.0.1 -U shop -d shop"]
    interval = "5s"
    timeout  = "3s"
    retries  = 10
  }
}

resource "docker_container" "app" {
  count = var.replicas

  name         = "${local.prefix}-app-${count.index}"
  hostname     = "${var.name}-app-${count.index}"
  image        = docker_image.app.image_id
  restart      = "unless-stopped"
  wait         = true
  wait_timeout = 90

  env = [
    "APP_ENV=${var.name}",
    "LOG_LEVEL=${var.log_level}",
    "CAT_GREETING=${var.cat_greeting}",
    "CATS_PER_PAGE=${var.cats_per_page}",
    "APP_SECRET=${var.app_secret}",
    "DATABASE_URL=${local.database_url}",
    "IMAGE_DIGEST=${split("@", var.image)[1]}",
  ]

  networks_advanced {
    name = docker_network.env.name
  }

  depends_on = [docker_container.db]
}

resource "docker_container" "proxy" {
  name    = "${local.prefix}-proxy"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  # nginx resolves the copies once, at startup, and a recreated copy can get a new
  # address. Naming their ids makes any new copy replace the proxy too;
  # replace_triggered_by does not fire when a copy is created rather than replaced.
  env = ["COPIES=${join(",", docker_container.app[*].id)}"]

  networks_advanced {
    name = docker_network.env.name
  }

  networks_advanced {
    name = var.edge_network
  }

  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      copies = docker_container.app[*].name
    })
  }
}
