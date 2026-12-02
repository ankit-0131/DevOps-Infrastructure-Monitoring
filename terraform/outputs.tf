output "network_name" {
  description = "Created Docker network"
  value       = docker_network.devops.name
}

output "mysql_volume" {
  description = "Created MySQL persistent volume"
  value       = docker_volume.mysql.name
}