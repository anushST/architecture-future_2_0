# =============================================================================
# Универсальный модуль для создания виртуальной машины в Yandex Cloud
# =============================================================================
# Данный модуль создает:
#   - Вторичный диск (yandex_compute_disk)
#   - Виртуальную машину (yandex_compute_instance) с загрузочным диском,
#     подключённым вторичным диском, сетевым интерфейсом и SSH-ключом
# =============================================================================

terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.89"
    }
  }
}

# -----------------------------------------------------------------------------
# Вторичный диск
# -----------------------------------------------------------------------------
resource "yandex_compute_disk" "secondary" {
  name = "${var.vm_name}-secondary-disk"
  zone = var.zone
  size = var.disk_size
  type = var.disk_type

  labels = merge(var.labels, {
    managed-by  = "terraform"
    attached-to = var.vm_name
  })
}

# -----------------------------------------------------------------------------
# Виртуальная машина
# -----------------------------------------------------------------------------
resource "yandex_compute_instance" "this" {
  name        = var.vm_name
  hostname    = var.vm_name
  zone        = var.zone
  platform_id = var.platform_id

  labels = merge(var.labels, {
    managed-by = "terraform"
  })

  # Вычислительные ресурсы
  resources {
    cores         = var.cores
    memory        = var.memory
    core_fraction = var.core_fraction
  }

  # Политика планирования (прерываемость)
  scheduling_policy {
    preemptible = var.preemptible
  }

  # Загрузочный диск
  boot_disk {
    initialize_params {
      image_id = var.boot_disk_image_id
      size     = var.boot_disk_size
      type     = var.boot_disk_type
    }
  }

  # Подключение вторичного диска
  secondary_disk {
    disk_id     = yandex_compute_disk.secondary.id
    auto_delete = var.secondary_disk_auto_delete
  }

  # Сетевой интерфейс
  network_interface {
    subnet_id = var.subnet_id
    nat       = var.nat_enabled
  }

  # Метаданные: SSH-ключ для доступа к ВМ
  metadata = {
    ssh-keys = "ubuntu:${var.ssh_public_key}"
  }
}
