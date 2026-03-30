# Конфигурация удалённого хранилища состояния Terraform (S3-совместимый бэкенд)
# Используется Yandex Object Storage, совместимый с протоколом S3
#
# Перед использованием необходимо:
# 1. Создать бакет в Yandex Object Storage
# 2. Создать сервисный аккаунт с ролью storage.editor
# 3. Сгенерировать статические ключи доступа (access_key / secret_key)
# 4. Передать ключи через переменные окружения:
#    export AWS_ACCESS_KEY_ID="<access_key>"
#    export AWS_SECRET_ACCESS_KEY="<secret_key>"

terraform {
  backend "s3" {
    # Имя бакета для хранения состояния
    bucket = "terraform-state-bucket"

    # Путь к файлу состояния внутри бакета
    key = "task2advanced/terraform.tfstate"

    # Регион (для Yandex Cloud используется ru-central1)
    region = "ru-central1"

    # Эндпоинты Yandex Object Storage
    endpoints = {
      s3 = "https://storage.yandexcloud.net"
    }

    # Пропускаем валидации, несовместимые с Yandex Object Storage
    skip_region_validation      = true
    skip_credentials_validation = true
    skip_requesting_account_id  = true

    # Пропускаем проверку контрольных сумм S3 (требуется для YC)
    skip_s3_checksum = true
  }
}
