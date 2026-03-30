# =============================================================================
# Параметры окружения STAGE (предпродакшн)
# =============================================================================
# Средняя конфигурация для интеграционного тестирования
# и предпродакшн-верификации. Приближена к prod.
# =============================================================================

# Параметры Yandex Cloud (заполнить перед использованием)
# cloud_id  = "b1g..."
# folder_id = "b1g..."
# token     = "y0_..."  # Рекомендуется передавать через переменную окружения TF_VAR_token

# Параметры ВМ
vm_name            = "stage-server"
cores              = 4
memory             = 8
core_fraction      = 50
boot_disk_image_id = "fd8emvfmfoaordspe1jr" # Ubuntu 22.04 LTS
boot_disk_size     = 15
boot_disk_type     = "network-ssd"
disk_size          = 50
disk_type          = "network-ssd"
platform_id        = "standard-v2"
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
  environment = "stage"
  project     = "architecture-future"
}
