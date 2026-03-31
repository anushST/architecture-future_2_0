# =====================================================
# Основная конфигурация инфраструктуры
# Демонстрация CI/CD пайплайна для Terraform
# =====================================================

# ---------------------------------------------------
# Сеть и подсеть
# Создаются, если vm_subnet_id не задан
# ---------------------------------------------------

resource "yandex_vpc_network" "this" {
  count       = var.vm_subnet_id == "" ? 1 : 0
  name        = "${var.vm_name}-network"
  description = "Сеть, созданная автоматически через CI/CD пайплайн"
  labels      = var.labels
}

resource "yandex_vpc_subnet" "this" {
  count          = var.vm_subnet_id == "" ? 1 : 0
  name           = "${var.vm_name}-subnet"
  description    = "Подсеть, созданная автоматически через CI/CD пайплайн"
  zone           = var.yc_zone
  network_id     = yandex_vpc_network.this[0].id
  v4_cidr_blocks = ["10.0.1.0/24"]
  labels         = var.labels
}

# Определяем идентификатор подсети: переданный или созданный
locals {
  subnet_id = var.vm_subnet_id != "" ? var.vm_subnet_id : yandex_vpc_subnet.this[0].id
}

# ---------------------------------------------------
# Виртуальная машина (Compute Instance)
# ---------------------------------------------------

resource "yandex_compute_instance" "this" {
  name        = var.vm_name
  platform_id = var.vm_platform_id
  zone        = var.yc_zone
  labels      = var.labels

  # Вычислительные ресурсы
  resources {
    cores         = var.vm_cores
    memory        = var.vm_memory
    core_fraction = var.vm_core_fraction
  }

  # Загрузочный диск
  boot_disk {
    initialize_params {
      image_id = var.vm_image_id
      size     = var.vm_disk_size
      type     = var.vm_disk_type
    }
  }

  # Сетевой интерфейс
  network_interface {
    subnet_id = local.subnet_id
    nat       = var.vm_nat
  }

  # Метаданные для SSH-доступа
  metadata = {
    ssh-keys = "ubuntu:${file(var.ssh_public_key_path)}"
  }

  # Политика планирования: прерываемая ВМ для экономии
  scheduling_policy {
    preemptible = var.vm_preemptible
  }

  # Не пересоздавать ВМ при изменении метаданных
  lifecycle {
    ignore_changes = [
      metadata
    ]
  }
}
