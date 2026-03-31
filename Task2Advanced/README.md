# Task 2 Advanced: CI/CD для Terraform с удалённым хранилищем состояния

## Обзор архитектуры

Данный проект реализует полноценный CI/CD пайплайн для автоматизации развёртывания инфраструктуры в Yandex Cloud с помощью Terraform и GitHub Actions.

### Схема работы

```
┌─────────────────────────────────────────────────────────────┐
│                    GitHub Repository                         │
│                                                              │
│  ┌──────────┐    ┌──────────┐    ┌──────────────────────┐   │
│  │ Pull     │───>│ terraform │───>│ Комментарий в PR     │   │
│  │ Request  │    │ plan     │    │ с результатом плана   │   │
│  └──────────┘    └──────────┘    └──────────────────────┘   │
│                                                              │
│  ┌──────────┐    ┌──────────┐    ┌──────────────────────┐   │
│  │ Push в   │───>│ terraform │───>│ terraform apply       │   │
│  │ main     │    │ plan     │    │ (с подтверждением)    │   │
│  └──────────┘    └──────────┘    └──────────────────────┘   │
│                                                              │
│  ┌──────────┐    ┌──────────┐    ┌──────────────────────┐   │
│  │ Ручной   │───>│ plan /   │───>│ apply / destroy       │   │
│  │ запуск   │    │ validate │    │ (с подтверждением)    │   │
│  └──────────┘    └──────────┘    └──────────────────────┘   │
└──────────────────────────────┬──────────────────────────────┘
                               │
                               ▼
                ┌──────────────────────────┐
                │   Yandex Object Storage  │
                │   (S3-совместимый)       │
                │                          │
                │  terraform.tfstate       │
                │  (удалённое состояние)   │
                └──────────────┬───────────┘
                               │
                               ▼
                ┌──────────────────────────┐
                │     Yandex Cloud         │
                │                          │
                │  ┌────────────────────┐  │
                │  │  VPC Network       │  │
                │  │  ┌──────────────┐  │  │
                │  │  │   Subnet     │  │  │
                │  │  │ ┌──────────┐ │  │  │
                │  │  │ │   VM     │ │  │  │
                │  │  │ └──────────┘ │  │  │
                │  │  └──────────────┘  │  │
                │  └────────────────────┘  │
                └──────────────────────────┘
```

### Структура проекта

```
Task2Advanced/
├── main.tf              # Основные ресурсы (сеть, подсеть, ВМ)
├── variables.tf         # Входные переменные
├── outputs.tf           # Выходные значения
├── backend.tf           # Конфигурация S3-совместимого бэкенда
├── providers.tf         # Конфигурация провайдера Yandex Cloud
├── .github/
│   └── workflows/
│       └── terraform.yml  # GitHub Actions CI/CD пайплайн
└── README.md            # Данный файл
```

---

## Предварительные требования

### 1. Создание бакета в Yandex Object Storage

Бакет для хранения состояния Terraform необходимо создать **до** первого запуска пайплайна.

```bash
# Установите и настройте Yandex Cloud CLI
curl -sSL https://storage.yandexcloud.net/yandexcloud-yc/install.sh | bash
yc init

# Создайте сервисный аккаунт для Terraform
yc iam service-account create --name terraform-sa

# Назначьте роли
SA_ID=$(yc iam service-account get terraform-sa --format json | jq -r '.id')
FOLDER_ID=$(yc config get folder-id)

yc resource-manager folder add-access-binding $FOLDER_ID \
  --role editor \
  --subject serviceAccount:$SA_ID

yc resource-manager folder add-access-binding $FOLDER_ID \
  --role storage.editor \
  --subject serviceAccount:$SA_ID

# Создайте статические ключи доступа для S3
yc iam access-key create --service-account-name terraform-sa
# Сохраните access_key.key_id и access_key.secret — они понадобятся далее

# Создайте бакет
yc storage bucket create \
  --name terraform-state-bucket \
  --default-storage-class standard \
  --max-size 1073741824
```

### 2. Настройка GitHub Secrets

Перейдите в **Settings > Secrets and variables > Actions** вашего репозитория и создайте следующие секреты:

| Секрет | Описание |
|--------|----------|
| `YC_TOKEN` | OAuth-токен или IAM-токен Yandex Cloud |
| `YC_CLOUD_ID` | Идентификатор облака (`yc config get cloud-id`) |
| `YC_FOLDER_ID` | Идентификатор каталога (`yc config get folder-id`) |
| `AWS_ACCESS_KEY_ID` | Ключ доступа для Object Storage (key_id из шага выше) |
| `AWS_SECRET_ACCESS_KEY` | Секретный ключ для Object Storage (secret из шага выше) |

### 3. Настройка Environment Protection Rules

Для безопасного применения изменений в production:

1. Перейдите в **Settings > Environments**
2. Создайте окружение `production`
3. Включите **Required reviewers** и добавьте ответственных
4. (Опционально) Настройте **Wait timer** для задержки перед применением
5. (Опционально) Ограничьте ветки, из которых можно деплоить: только `main`

---

## Описание пайплайна

### Триггеры запуска

| Событие | Описание | Задание |
|---------|----------|---------|
| Pull Request в `main` | Любой PR с изменениями в `Task2Advanced/` | `terraform-plan` |
| Push в `main` | Мерж PR или прямой push | `terraform-apply` |
| Ручной запуск | Через Actions > Run workflow | По выбору: plan / apply / destroy |

### Этапы задания `terraform-plan`

Выполняется **автоматически на каждый Pull Request**:

1. **Checkout** -- получение исходного кода из репозитория
2. **Setup Terraform** -- установка указанной версии Terraform (1.7.0)
3. **Format Check** -- проверка форматирования кода (`terraform fmt -check`)
4. **Init** -- инициализация провайдеров и S3-бэкенда для состояния
5. **Validate** -- валидация синтаксиса и конфигурации
6. **Plan** -- генерация плана изменений и сохранение в файл
7. **Sanitize** -- очистка вывода плана от чувствительных данных
8. **Comment PR** -- публикация результата плана в комментарии PR (обновляется при каждом запуске)

### Этапы задания `terraform-apply`

Выполняется **при push в main** или **ручном запуске с action=apply**:

1. **Checkout** -- получение исходного кода
2. **Setup Terraform** -- установка Terraform
3. **Init** -- инициализация бэкенда
4. **Plan** -- повторное планирование (для актуальности)
5. **Apply** -- применение плана (`-auto-approve`)
6. **Show Outputs** -- вывод результатов развёртывания

> Требует подтверждения через GitHub Environment Protection Rules.

### Этапы задания `terraform-destroy`

Выполняется **только при ручном запуске** с action=destroy:

1. **Checkout** -- получение исходного кода
2. **Setup Terraform** -- установка Terraform
3. **Init** -- инициализация бэкенда
4. **Plan Destroy** -- планирование удаления ресурсов
5. **Destroy** -- удаление всех управляемых ресурсов

> Требует подтверждения через GitHub Environment Protection Rules.

---

## Безопасность

### Хранение состояния

- Состояние Terraform хранится удалённо в Yandex Object Storage (S3-совместимый бэкенд)
- **Шифрование на стороне сервера**: Object Storage шифрует данные по умолчанию (SSE)
- **Блокировка состояния**: предотвращает параллельные изменения (автоматически через S3 backend)
- Файл состояния **никогда** не сохраняется в репозитории

### Управление секретами

- Все чувствительные данные хранятся в **GitHub Encrypted Secrets**
- Секреты передаются через переменные окружения, а не через аргументы командной строки
- Переменная `yc_token` помечена как `sensitive = true` в Terraform -- её значение не отображается в логах
- Вывод плана **санитизируется** перед публикацией в PR: токены и ключи маскируются
- `terraform_wrapper: false` в задании apply предотвращает утечку данных в stdout

### Контроль доступа

- **Environment Protection Rules**: применение изменений требует одобрения ревьюера
- **Concurrency control**: запрещены параллельные запуски для одной ветки
- **Path filtering**: пайплайн запускается только при изменениях в `Task2Advanced/`
- **Минимальные права**: `permissions: contents: read, pull-requests: write`
- **Сервисный аккаунт**: используйте отдельный сервисный аккаунт с минимальными ролями

### Рекомендации

- Регулярно ротируйте статические ключи доступа
- Используйте IAM-токен вместо OAuth-токена для продакшн-окружения
- Включите версионирование бакета для возможности отката состояния
- Настройте политику жизненного цикла для автоматической очистки старых версий
- Используйте `yc lockbox` для дополнительного шифрования чувствительных данных

---

## Локальный запуск

### Инициализация

```bash
cd Task2Advanced

# Экспорт переменных окружения для S3-бэкенда
export AWS_ACCESS_KEY_ID="<ваш_access_key>"
export AWS_SECRET_ACCESS_KEY="<ваш_secret_key>"

# Инициализация
terraform init

# Или с явным указанием ключей
terraform init \
  -backend-config="access_key=$AWS_ACCESS_KEY_ID" \
  -backend-config="secret_key=$AWS_SECRET_ACCESS_KEY"
```

### Планирование и применение

```bash
# Экспорт переменных Yandex Cloud
export TF_VAR_yc_token="<ваш_токен>"
export TF_VAR_yc_cloud_id="<ваш_cloud_id>"
export TF_VAR_yc_folder_id="<ваш_folder_id>"

# Планирование
terraform plan -out=tfplan

# Применение
terraform apply tfplan

# Просмотр результатов
terraform output
```

### Удаление ресурсов

```bash
terraform destroy
```

---

## Устранение неполадок

### Ошибка: "Error acquiring the state lock"

Состояние заблокировано другим процессом. Убедитесь, что другой запуск пайплайна не выполняется. Для принудительной разблокировки:

```bash
terraform force-unlock <LOCK_ID>
```

> Используйте с осторожностью! Убедитесь, что никто не работает с состоянием.

### Ошибка: "Error configuring S3 Backend"

Проверьте:
1. Бакет `terraform-state-bucket` существует
2. Ключи доступа корректны и не отозваны
3. Сервисный аккаунт имеет роль `storage.editor`
4. Эндпоинт `https://storage.yandexcloud.net` доступен

```bash
# Проверка доступа к бакету
aws s3 ls s3://terraform-state-bucket/ \
  --endpoint-url https://storage.yandexcloud.net
```

### Ошибка: "Access denied" при terraform apply

Проверьте:
1. Токен Yandex Cloud не истёк
2. Сервисный аккаунт имеет роль `editor` на каталог
3. Квоты каталога не исчерпаны

```bash
# Проверка токена
yc iam create-token

# Проверка прав сервисного аккаунта
yc resource-manager folder list-access-bindings <FOLDER_ID>
```

### Ошибка: "No matching image found" при создании ВМ

Образ мог устареть. Найдите актуальный:

```bash
yc compute image list --folder-id standard-images \
  --format json | jq '.[] | select(.family == "ubuntu-2204-lts") | .id'
```

Обновите значение переменной `vm_image_id`.

### План показывает неожиданные изменения

Возможные причины:
- Кто-то изменил ресурсы вручную через консоль (drift)
- Состояние рассинхронизировано

```bash
# Обновление состояния без применения изменений
terraform refresh

# Импорт вручную созданного ресурса
terraform import yandex_compute_instance.this <INSTANCE_ID>
```

### Пайплайн не запускается

Проверьте:
1. Файлы изменены в директории `Task2Advanced/`
2. PR направлен в ветку `main`
3. Workflow файл корректно отформатирован (YAML)
4. Все необходимые секреты настроены в GitHub

---

## Полезные команды

```bash
# Просмотр текущего состояния
terraform show

# Список управляемых ресурсов
terraform state list

# Детали конкретного ресурса
terraform state show yandex_compute_instance.this

# Форматирование кода
terraform fmt -recursive

# Граф зависимостей (для визуализации)
terraform graph | dot -Tpng > graph.png
```
