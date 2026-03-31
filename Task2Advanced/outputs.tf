# =====================================================
# Выходные значения
# =====================================================

output "vm_id" {
  description = "Идентификатор созданной виртуальной машины"
  value       = yandex_compute_instance.this.id
}

output "vm_name" {
  description = "Имя виртуальной машины"
  value       = yandex_compute_instance.this.name
}

output "vm_internal_ip" {
  description = "Внутренний IP-адрес виртуальной машины"
  value       = yandex_compute_instance.this.network_interface[0].ip_address
}

output "vm_external_ip" {
  description = "Внешний (публичный) IP-адрес виртуальной машины"
  value       = var.vm_nat ? yandex_compute_instance.this.network_interface[0].nat_ip_address : "NAT отключён"
}

output "vm_fqdn" {
  description = "Полное доменное имя виртуальной машины"
  value       = yandex_compute_instance.this.fqdn
}

output "vm_zone" {
  description = "Зона доступности виртуальной машины"
  value       = yandex_compute_instance.this.zone
}

output "network_id" {
  description = "Идентификатор сети"
  value       = var.vm_subnet_id == "" ? yandex_vpc_network.this[0].id : "Используется существующая подсеть"
}

output "subnet_id" {
  description = "Идентификатор подсети"
  value       = local.subnet_id
}

output "ssh_connection" {
  description = "Команда для подключения по SSH"
  value       = var.vm_nat ? "ssh ubuntu@${yandex_compute_instance.this.network_interface[0].nat_ip_address}" : "NAT отключён, используйте внутренний IP"
}
