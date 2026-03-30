# =============================================================================
# Параметры окружения DEV (разработка)
# =============================================================================
# Минимальная конфигурация для разработки и тестирования.
# Прерываемая ВМ для экономии бюджета.
# =============================================================================

# Параметры Yandex Cloud (заполнить перед использованием)
# cloud_id  = "b1g..."
# folder_id = "b1g..."
# token     = "y0_..."  # Рекомендуется передавать через переменную окружения TF_VAR_token

# Параметры ВМ
vm_name            = "dev-server"
cores              = 2
memory             = 2
core_fraction      = 20
boot_disk_image_id = "fd8emvfmfoaordspe1jr" # Ubuntu 22.04 LTS
boot_disk_size     = 10
boot_disk_type     = "network-hdd"
disk_size          = 20
disk_type          = "network-hdd"
platform_id        = "standard-v1"
zone               = "ru-central1-a"
preemptible        = true

# Сеть (заполнить перед использованием)
# subnet_id = "e9b..."

# NAT
nat_enabled = true

# SSH-ключ (заполнить перед использованием)
# ssh_public_key = "ssh-ed25519 AAAA..."

# Метки
labels = {
  environment = "dev"
  project     = "architecture-future"
}
