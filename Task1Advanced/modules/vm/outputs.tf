# =============================================================================
# Выходные значения модуля VM
# =============================================================================

output "vm_id" {
  description = "Идентификатор созданной виртуальной машины"
  value       = yandex_compute_instance.this.id
}

output "vm_name" {
  description = "Имя виртуальной машины"
  value       = yandex_compute_instance.this.name
}

output "internal_ip" {
  description = "Внутренний IP-адрес ВМ"
  value       = yandex_compute_instance.this.network_interface[0].ip_address
}

output "external_ip" {
  description = "Внешний (публичный) IP-адрес ВМ (если включён NAT)"
  value       = try(yandex_compute_instance.this.network_interface[0].nat_ip_address, null)
}

output "disk_id" {
  description = "Идентификатор вторичного диска"
  value       = yandex_compute_disk.secondary.id
}

output "fqdn" {
  description = "Полное доменное имя (FQDN) виртуальной машины"
  value       = yandex_compute_instance.this.fqdn
}
