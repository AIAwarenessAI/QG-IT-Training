variable "data_subnet_id" {
  type        = string
  description = "Subnet for the database (fictional)"
}

variable "pg_private_dns_zone_id" {
  type        = string
  description = "Private DNS zone for the database (fictional)"
}

variable "pg_admin_password" {
  type        = string
  sensitive   = true
  description = "Set from the pipeline secret store. Never commit a value."
}
