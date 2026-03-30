# =============================================================================
# Выходные значения окружения STAGE
# =============================================================================

output "vm_id" {
  description = "Идентификатор виртуальной машины"
  value       = module.vm.vm_id
}

output "vm_name" {
  description = "Имя виртуальной машины"
  value       = module.vm.vm_name
}

output "internal_ip" {
  description = "Внутренний IP-адрес ВМ"
  value       = module.vm.internal_ip
}

output "external_ip" {
  description = "Внешний IP-адрес ВМ"
  value       = module.vm.external_ip
}

output "disk_id" {
  description = "Идентификатор вторичного диска"
  value       = module.vm.disk_id
}

output "fqdn" {
  description = "FQDN виртуальной машины"
  value       = module.vm.fqdn
}
