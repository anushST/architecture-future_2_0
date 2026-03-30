# =====================================================
# Переменные для подключения к Yandex Cloud
# =====================================================

variable "yc_token" {
  description = "OAuth-токен или IAM-токен для аутентификации в Yandex Cloud"
  type        = string
  sensitive   = true
}

variable "yc_cloud_id" {
  description = "Идентификатор облака Yandex Cloud"
  type        = string
}

variable "yc_folder_id" {
  description = "Идентификатор каталога (folder) в Yandex Cloud"
  type        = string
}

variable "yc_zone" {
  description = "Зона доступности по умолчанию"
  type        = string
  default     = "ru-central1-a"
}

# =====================================================
# Переменные для виртуальной машины
# =====================================================

variable "vm_name" {
  description = "Имя виртуальной машины"
  type        = string
  default     = "ci-cd-demo-vm"
}

variable "vm_platform_id" {
  description = "Идентификатор платформы (Intel Broadwell, Ice Lake и т.д.)"
  type        = string
  default     = "standard-v3"
}

variable "vm_cores" {
  description = "Количество виртуальных ядер процессора"
  type        = number
  default     = 2
}

variable "vm_memory" {
  description = "Объём оперативной памяти в ГБ"
  type        = number
  default     = 2
}

variable "vm_core_fraction" {
  description = "Гарантированная доля CPU в процентах"
  type        = number
  default     = 20
}

variable "vm_image_id" {
  description = "Идентификатор образа загрузочного диска"
  type        = string
  default     = "fd8emvfmfoaordspe1jr" # Ubuntu 22.04 LTS
}

variable "vm_disk_size" {
  description = "Размер загрузочного диска в ГБ"
  type        = number
  default     = 20
}

variable "vm_disk_type" {
  description = "Тип загрузочного диска (network-hdd, network-ssd)"
  type        = string
  default     = "network-hdd"
}

variable "vm_preemptible" {
  description = "Создать прерываемую (preemptible) ВМ для экономии"
  type        = bool
  default     = true
}

variable "vm_nat" {
  description = "Назначить публичный IP-адрес"
  type        = bool
  default     = true
}

variable "vm_subnet_id" {
  description = "Идентификатор подсети для размещения ВМ"
  type        = string
  default     = ""
}

variable "ssh_public_key_path" {
  description = "Путь к файлу публичного SSH-ключа для доступа к ВМ"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "labels" {
  description = "Метки (labels) для ресурсов"
  type        = map(string)
  default = {
    environment = "dev"
    managed_by  = "terraform"
    project     = "task2-advanced"
  }
}
