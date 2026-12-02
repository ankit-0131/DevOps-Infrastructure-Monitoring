resource "docker_network" "devops" {
  name   = var.network_name
  driver = "bridge"
}

resource "docker_volume" "mysql" {
  name = var.volume_name
}