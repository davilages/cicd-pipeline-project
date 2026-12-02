terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

# app and redis share this network, so the app can reach redis by its alias
resource "docker_network" "app_net" {
  name = "cicd-net"
}

# redis keeps its data here
resource "docker_volume" "redis_data" {
  name = "cicd-redis-data"
}

# redis comes straight from Docker Hub
resource "docker_image" "redis" {
  name         = "redis:7-alpine"
  keep_locally = true
}

resource "docker_container" "redis" {
  name  = "cicd-redis"
  image = docker_image.redis.image_id

  networks_advanced {
    name    = docker_network.app_net.name
    aliases = ["redis"]
  }

  volumes {
    volume_name    = docker_volume.redis_data.name
    container_path = "/data"
  }
}

# the app image isn't pulled from anywhere, the workflow builds it right before terraform apply
resource "docker_container" "app" {
  name  = "cicd-app"
  image = var.app_image

  env = [
    "REDIS_HOST=redis",
    "REDIS_PORT=6379",
  ]

  networks_advanced {
    name = docker_network.app_net.name
  }

  ports {
    internal = 5000
    external = var.app_port
  }

  depends_on = [docker_container.redis]
}
