# Задание 3 (Advanced): Архитектура и управление рисками платформы "Будущее 2.0"

## Описание

Данный каталог содержит архитектурные артефакты и документы управления рисками для трёхлетней трансформации платформы "Будущее 2.0" — перехода от монолитной архитектуры (DWH на SQL Server 2008, PowerBuilder, Apache Camel ESB) к event-driven Data Mesh платформе на базе Apache Kafka, Kubernetes и облачной инфраструктуры.

## Состав артефактов

| Файл | Описание |
|------|----------|
| `c4-context.puml` | C4 Context диаграмма — верхнеуровневое представление системы, внешних акторов и интегрируемых систем |
| `c4-container.puml` | C4 Container диаграмма — целевая архитектура (горизонт 3 года): доменные сервисы, Event Streaming Platform, Self-Service BI, Legacy Bridge |
| `c4-component.puml` | C4 Component диаграмма — детальная структура Data Platform / Self-Service Portal: ingestion, stream processing, data products, query engine, access control |
| `risk-map.md` | Карта рисков — 15 рисков с оценкой вероятности, влияния и уровня. Тепловая карта. Распределение по категориям |
| `risk-management.md` | План управления рисками — стратегии митигации, ответственные, сроки, метрики успеха и запасные планы для каждого риска |

## Как рендерить PlantUML диаграммы

### Вариант 1: Онлайн-сервис PlantUML

Откройте [PlantUML Web Server](https://www.plantuml.com/plantuml/uml/) и вставьте содержимое `.puml`-файла.

### Вариант 2: Локальная генерация (требуется Java)

```bash
# Установка PlantUML (macOS)
brew install plantuml

# Установка PlantUML (Ubuntu/Debian)
sudo apt-get install plantuml

# Генерация PNG из всех диаграмм
plantuml -tpng c4-context.puml
plantuml -tpng c4-container.puml
plantuml -tpng c4-component.puml

# Генерация SVG (рекомендуется для документации)
plantuml -tsvg c4-context.puml
plantuml -tsvg c4-container.puml
plantuml -tsvg c4-component.puml
```

### Вариант 3: VS Code

Установите расширение [PlantUML](https://marketplace.visualstudio.com/items?itemName=jebbs.plantuml) для VS Code. Предпросмотр: `Alt+D`.

### Вариант 4: IntelliJ IDEA

Установите плагин "PlantUML Integration" из Marketplace. Предпросмотр открывается автоматически при открытии `.puml`-файла.

> **Важно:** Диаграммы используют библиотеку [C4-PlantUML](https://github.com/plantuml-stdlib/C4-PlantUML). При локальной генерации требуется доступ к интернету для загрузки макросов (`!include` из GitHub). Для офлайн-генерации клонируйте репозиторий C4-PlantUML и замените URL на локальные пути.

## Структура C4-диаграмм

```
Context (c4-context.puml)
  Кто использует систему? С какими внешними системами взаимодействует?
    |
    v
Container (c4-container.puml)
  Из каких крупных технических блоков состоит целевая система?
    |
    v
Component (c4-component.puml)
  Как устроена Data Platform / Self-Service Portal внутри?
```

## Связь с фазами трансформации

- **Фаза 1 (0-6 мес.):** Пилот в 1-2 доменах, базовая event-инфраструктура, Legacy Bridge.
- **Фаза 2 (6-18 мес.):** Расширение на критичные домены, streaming data marts, ACL для приобретений.
- **Фаза 3 (18-36 мес.):** Вывод синхронных интеграций, полная доменная аналитика, географическое расширение.
