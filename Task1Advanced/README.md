# Task 1 Advanced: Универсальный Terraform-модуль для создания ВМ в Yandex Cloud

## Описание

Универсальный переиспользуемый Terraform-модуль для провижининга виртуальных машин
в Yandex Cloud. Модуль поддерживает развертывание в трех окружениях: **dev**, **stage** и **prod**
с различными конфигурациями ресурсов.

## Структура проекта

```
Task1Advanced/
├── README.md                  # Документация проекта
├── modules/
│   └── vm/
│       ├── main.tf            # Ресурсы: ВМ + вторичный диск
│       ├── variables.tf       # Входные переменные модуля
│       └── outputs.tf         # Выходные значения модуля
└── envs/
    ├── dev/                   # Окружение разработки
    │   ├── main.tf
    │   ├── variables.tf
    │   ├── terraform.tfvars
    │   └── outputs.tf
    ├── stage/                 # Предпродакшн-окружение
    │   ├── main.tf
    │   ├── variables.tf
    │   ├── terraform.tfvars
    │   └── outputs.tf
    └── prod/                  # Продакшн-окружение
        ├── main.tf
        ├── variables.tf
        ├── terraform.tfvars
        └── outputs.tf
```

## Создаваемые ресурсы

Модуль создает следующие ресурсы в Yandex Cloud:

| Ресурс | Тип | Описание |
|--------|-----|----------|
| Виртуальная машина | `yandex_compute_instance` | ВМ с настраиваемыми ядрами, памятью, платформой |
| Вторичный диск | `yandex_compute_disk` | Дополнительный диск с настраиваемым размером и типом |

## Параметры модуля (входные переменные)

| Переменная | Тип | По умолчанию | Описание |
|-----------|-----|-------------|----------|
| `vm_name` | `string` | -- | Имя виртуальной машины |
| `cores` | `number` | -- | Количество ядер CPU |
| `memory` | `number` | -- | Объем RAM в ГБ |
| `core_fraction` | `number` | `100` | Гарантированная доля vCPU (%) |
| `boot_disk_image_id` | `string` | -- | ID образа загрузочного диска |
| `boot_disk_size` | `number` | `10` | Размер загрузочного диска (ГБ) |
| `boot_disk_type` | `string` | `"network-hdd"` | Тип загрузочного диска |
| `disk_size` | `number` | -- | Размер вторичного диска (ГБ) |
| `disk_type` | `string` | `"network-hdd"` | Тип вторичного диска |
| `secondary_disk_auto_delete` | `bool` | `true` | Удалять вторичный диск с ВМ |
| `subnet_id` | `string` | -- | ID подсети |
| `nat_enabled` | `bool` | `true` | Включить публичный IP |
| `ssh_public_key` | `string` | -- | SSH-ключ для доступа |
| `zone` | `string` | `"ru-central1-a"` | Зона доступности |
| `platform_id` | `string` | `"standard-v1"` | Аппаратная платформа |
| `preemptible` | `bool` | `false` | Прерываемая ВМ |
| `labels` | `map(string)` | `{}` | Метки ресурсов |

## Выходные значения модуля

| Выход | Описание |
|-------|----------|
| `vm_id` | Идентификатор ВМ |
| `vm_name` | Имя ВМ |
| `internal_ip` | Внутренний IP-адрес |
| `external_ip` | Внешний IP-адрес (если NAT включен) |
| `disk_id` | Идентификатор вторичного диска |
| `fqdn` | Полное доменное имя ВМ |

## Конфигурации окружений

| Параметр | Dev | Stage | Prod |
|----------|-----|-------|------|
| Ядра | 2 | 4 | 8 |
| Память (ГБ) | 2 | 8 | 16 |
| Доля vCPU | 20% | 50% | 100% |
| Загрузочный диск | 10 ГБ HDD | 15 ГБ SSD | 20 ГБ SSD |
| Вторичный диск | 20 ГБ HDD | 50 ГБ SSD | 100 ГБ SSD |
| Платформа | standard-v1 | standard-v2 | standard-v3 |
| Прерываемая | Да | Да | Нет |

## Предварительные требования

1. Установлен [Terraform](https://www.terraform.io/downloads) >= 1.0
2. Аккаунт в [Yandex Cloud](https://cloud.yandex.ru/)
3. Получены `cloud_id`, `folder_id` и OAuth-токен
4. Создана подсеть и получен `subnet_id`
5. Сгенерирован SSH-ключ

## Запуск

### 1. Подготовка

Перед запуском необходимо заполнить обязательные параметры в `terraform.tfvars`
выбранного окружения:

- `cloud_id` -- идентификатор облака
- `folder_id` -- идентификатор каталога
- `subnet_id` -- идентификатор подсети
- `ssh_public_key` -- публичный SSH-ключ

Токен рекомендуется передавать через переменную окружения:

```bash
export TF_VAR_token="y0_AgAAAAA..."
```

### 2. Развертывание (пример для dev)

```bash
cd envs/dev
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

### 3. Развертывание для других окружений

```bash
# Stage
cd envs/stage
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars

# Prod
cd envs/prod
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

### 4. Просмотр результатов

```bash
terraform output
```

### 5. Удаление ресурсов

```bash
terraform destroy -var-file=terraform.tfvars
```

## Безопасность

- Токен доступа **никогда** не хранится в `terraform.tfvars`. Используйте переменную
  окружения `TF_VAR_token`.
- Файлы `*.tfstate` и `*.tfstate.backup` должны быть добавлены в `.gitignore`.
- Для продакшн-использования рекомендуется хранить state в удаленном backend
  (например, Yandex Object Storage).
