variable "network_name" {
  description = "Docker network name"
  type        = string
  default     = "devops-network"
}

variable "volume_name" {
  description = "MySQL persistent volume name"
  type        = string
  default     = "mysql_data"
}