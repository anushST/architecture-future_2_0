# =============================================================================
# Параметры окружения PROD (продакшн)
# =============================================================================
# Максимальная конфигурация для боевой нагрузки.
# НЕ прерываемая ВМ, SSD-диски, полная доля vCPU.
# =============================================================================

# Параметры Yandex Cloud (заполнить перед использованием)
# cloud_id  = "b1g..."
# folder_id = "b1g..."
# token     = "y0_..."  # Рекомендуется передавать через переменную окружения TF_VAR_token

# Параметры ВМ
vm_name            = "prod-server"
cores              = 8
memory             = 16
core_fraction      = 100
boot_disk_image_id = "fd8emvfmfoaordspe1jr" # Ubuntu 22.04 LTS
boot_disk_size     = 20
boot_disk_type     = "network-ssd"
disk_size          = 100
disk_type          = "network-ssd"
platform_id        = "standard-v3"
zone               = "ru-central1-a"
preemptible        = false

# Сеть (заполнить перед использованием)
# subnet_id = "e9b..."

# NAT
nat_enabled = true

# SSH-ключ (заполнить перед использованием)
# ssh_public_key = "ssh-ed25519 AAAA..."

# Метки
labels = {
  environment = "prod"
  project     = "architecture-future"
}
