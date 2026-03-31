# =============================================================================
# Входные переменные модуля VM
# =============================================================================

# -----------------------------------------------------------------------------
# Основные параметры ВМ
# -----------------------------------------------------------------------------

variable "vm_name" {
  description = "Имя виртуальной машины"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,61}[a-z0-9]$", var.vm_name))
    error_message = "Имя ВМ должно начинаться с буквы, содержать только строчные латинские буквы, цифры и дефисы, длиной от 3 до 63 символов."
  }
}

variable "cores" {
  description = "Количество ядер процессора"
  type        = number

  validation {
    condition     = contains([2, 4, 6, 8, 10, 12, 14, 16, 20, 24, 28, 32], var.cores)
    error_message = "Допустимые значения ядер: 2, 4, 6, 8, 10, 12, 14, 16, 20, 24, 28, 32."
  }
}

variable "memory" {
  description = "Объём оперативной памяти в ГБ"
  type        = number

  validation {
    condition     = var.memory >= 1 && var.memory <= 256
    error_message = "Объём памяти должен быть от 1 до 256 ГБ."
  }
}

variable "core_fraction" {
  description = "Гарантированная доля vCPU в процентах (5, 20, 50, 100)"
  type        = number
  default     = 100

  validation {
    condition     = contains([5, 20, 50, 100], var.core_fraction)
    error_message = "Допустимые значения core_fraction: 5, 20, 50, 100."
  }
}

# -----------------------------------------------------------------------------
# Параметры дисков
# -----------------------------------------------------------------------------

variable "boot_disk_image_id" {
  description = "ID образа для загрузочного диска"
  type        = string
}

variable "boot_disk_size" {
  description = "Размер загрузочного диска в ГБ"
  type        = number
  default     = 10

  validation {
    condition     = var.boot_disk_size >= 1 && var.boot_disk_size <= 4096
    error_message = "Размер загрузочного диска должен быть от 1 до 4096 ГБ."
  }
}

variable "boot_disk_type" {
  description = "Тип загрузочного диска (network-hdd, network-ssd, network-ssd-nonreplicated)"
  type        = string
  default     = "network-hdd"

  validation {
    condition     = contains(["network-hdd", "network-ssd", "network-ssd-nonreplicated"], var.boot_disk_type)
    error_message = "Допустимые типы диска: network-hdd, network-ssd, network-ssd-nonreplicated."
  }
}

variable "disk_size" {
  description = "Размер вторичного диска в ГБ"
  type        = number

  validation {
    condition     = var.disk_size >= 1 && var.disk_size <= 4096
    error_message = "Размер вторичного диска должен быть от 1 до 4096 ГБ."
  }
}

variable "disk_type" {
  description = "Тип вторичного диска (network-hdd, network-ssd, network-ssd-nonreplicated)"
  type        = string
  default     = "network-hdd"

  validation {
    condition     = contains(["network-hdd", "network-ssd", "network-ssd-nonreplicated"], var.disk_type)
    error_message = "Допустимые типы диска: network-hdd, network-ssd, network-ssd-nonreplicated."
  }
}

variable "secondary_disk_auto_delete" {
  description = "Автоматически удалять вторичный диск при удалении ВМ"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# Сетевые параметры
# -----------------------------------------------------------------------------

variable "subnet_id" {
  description = "ID подсети для сетевого интерфейса ВМ"
  type        = string
}

variable "nat_enabled" {
  description = "Включить NAT (публичный IP-адрес) для ВМ"
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# SSH-доступ
# -----------------------------------------------------------------------------

variable "ssh_public_key" {
  description = "Публичный SSH-ключ для доступа к ВМ"
  type        = string
}

# -----------------------------------------------------------------------------
# Параметры размещения
# -----------------------------------------------------------------------------

variable "zone" {
  description = "Зона доступности Yandex Cloud"
  type        = string
  default     = "ru-central1-a"

  validation {
    condition     = contains(["ru-central1-a", "ru-central1-b", "ru-central1-d"], var.zone)
    error_message = "Допустимые зоны: ru-central1-a, ru-central1-b, ru-central1-d."
  }
}

variable "platform_id" {
  description = "Идентификатор аппаратной платформы (standard-v1, standard-v2, standard-v3)"
  type        = string
  default     = "standard-v1"

  validation {
    condition     = contains(["standard-v1", "standard-v2", "standard-v3"], var.platform_id)
    error_message = "Допустимые платформы: standard-v1, standard-v2, standard-v3."
  }
}

# -----------------------------------------------------------------------------
# Политика планирования
# -----------------------------------------------------------------------------

variable "preemptible" {
  description = "Прерываемая ВМ (true — ВМ может быть остановлена Yandex Cloud в любой момент)"
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# Метки
# -----------------------------------------------------------------------------

variable "labels" {
  description = "Метки для ресурсов (ключ-значение)"
  type        = map(string)
  default     = {}
}
