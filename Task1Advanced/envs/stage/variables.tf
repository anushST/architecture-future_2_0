# =============================================================================
# Переменные для окружения STAGE
# =============================================================================

# -----------------------------------------------------------------------------
# Параметры провайдера Yandex Cloud
# -----------------------------------------------------------------------------

variable "cloud_id" {
  description = "Идентификатор облака Yandex Cloud"
  type        = string
}

variable "folder_id" {
  description = "Идентификатор каталога Yandex Cloud"
  type        = string
}

variable "token" {
  description = "OAuth-токен или IAM-токен для аутентификации в Yandex Cloud"
  type        = string
  sensitive   = true
}

# -----------------------------------------------------------------------------
# Параметры виртуальной машины
# -----------------------------------------------------------------------------

variable "vm_name" {
  description = "Имя виртуальной машины"
  type        = string
}

variable "cores" {
  description = "Количество ядер процессора"
  type        = number
}

variable "memory" {
  description = "Объём оперативной памяти в ГБ"
  type        = number
}

variable "core_fraction" {
  description = "Гарантированная доля vCPU в процентах"
  type        = number
  default     = 100
}

variable "boot_disk_image_id" {
  description = "ID образа для загрузочного диска"
  type        = string
}

variable "boot_disk_size" {
  description = "Размер загрузочного диска в ГБ"
  type        = number
  default     = 10
}

variable "boot_disk_type" {
  description = "Тип загрузочного диска"
  type        = string
  default     = "network-hdd"
}

variable "disk_size" {
  description = "Размер вторичного диска в ГБ"
  type        = number
}

variable "disk_type" {
  description = "Тип вторичного диска"
  type        = string
  default     = "network-hdd"
}

variable "secondary_disk_auto_delete" {
  description = "Автоматически удалять вторичный диск при удалении ВМ"
  type        = bool
  default     = true
}

variable "subnet_id" {
  description = "ID подсети для сетевого интерфейса ВМ"
  type        = string
}

variable "nat_enabled" {
  description = "Включить NAT (публичный IP-адрес) для ВМ"
  type        = bool
  default     = true
}

variable "ssh_public_key" {
  description = "Публичный SSH-ключ для доступа к ВМ"
  type        = string
}

variable "zone" {
  description = "Зона доступности Yandex Cloud"
  type        = string
  default     = "ru-central1-a"
}

variable "platform_id" {
  description = "Идентификатор аппаратной платформы"
  type        = string
  default     = "standard-v1"
}

variable "preemptible" {
  description = "Прерываемая ВМ"
  type        = bool
  default     = false
}

variable "labels" {
  description = "Метки для ресурсов"
  type        = map(string)
  default     = {}
}
