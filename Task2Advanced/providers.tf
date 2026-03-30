# Конфигурация провайдера Yandex Cloud
# Документация: https://registry.terraform.io/providers/yandex-cloud/yandex/latest/docs

terraform {
  required_version = ">= 1.0"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.100.0"
    }
  }
}

# Провайдер Yandex Cloud
# Параметры аутентификации передаются через переменные
provider "yandex" {
  token     = var.yc_token
  cloud_id  = var.yc_cloud_id
  folder_id = var.yc_folder_id
  zone      = var.yc_zone
}
