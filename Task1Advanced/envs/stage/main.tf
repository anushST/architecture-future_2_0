# =============================================================================
# Окружение: STAGE (предпродакшн)
# =============================================================================

terraform {
  required_version = ">= 1.0"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.89"
    }
  }
}

# -----------------------------------------------------------------------------
# Провайдер Yandex Cloud
# -----------------------------------------------------------------------------
provider "yandex" {
  token     = var.token
  cloud_id  = var.cloud_id
  folder_id = var.folder_id
  zone      = var.zone
}

# -----------------------------------------------------------------------------
# Модуль виртуальной машины
# -----------------------------------------------------------------------------
module "vm" {
  source = "../../modules/vm"

  vm_name            = var.vm_name
  cores              = var.cores
  memory             = var.memory
  core_fraction      = var.core_fraction
  boot_disk_image_id = var.boot_disk_image_id
  boot_disk_size     = var.boot_disk_size
  boot_disk_type     = var.boot_disk_type
  disk_size          = var.disk_size
  disk_type          = var.disk_type
  subnet_id          = var.subnet_id
  nat_enabled        = var.nat_enabled
  ssh_public_key     = var.ssh_public_key
  zone               = var.zone
  platform_id        = var.platform_id
  preemptible        = var.preemptible
  labels             = var.labels

  secondary_disk_auto_delete = var.secondary_disk_auto_delete
}
