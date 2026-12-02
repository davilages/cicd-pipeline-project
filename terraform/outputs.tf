output "app_url" {
  value = "http://localhost:${var.app_port}"
}

output "app_container" {
  value = docker_container.app.name
}

output "redis_container" {
  value = docker_container.redis.name
}

output "network" {
  value = docker_network.app_net.name
}
