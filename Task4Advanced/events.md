# Каталог доменных событий платформы "Будущее 2.0"

## Содержание

1. [Пациентский домен](#1-пациентский-домен)
2. [Клинический домен](#2-клинический-домен)
3. [Финансовый домен](#3-финансовый-домен)
4. [Банковский домен](#4-банковский-домен)
5. [ИИ-диагностика](#5-ии-диагностика)
6. [HR / Персонал](#6-hr--персонал)
7. [Инвентаризация](#7-инвентаризация)
8. [Аналитический домен](#8-аналитический-домен)
9. [Интеграционный домен](#9-интеграционный-домен)
10. [Общие соглашения по контрактам](#10-общие-соглашения-по-контрактам)

---

## 10. Общие соглашения по контрактам

Все доменные события следуют единому формату конверта:

```json
{
  "eventId": "UUID",
  "eventType": "string",
  "version": "int",
  "timestamp": "ISO-8601",
  "source": "string (домен-источник)",
  "correlationId": "UUID",
  "causationId": "UUID",
  "payload": { ... }
}
```

Типы данных в контрактах:
- `UUID` -- универсальный идентификатор (RFC 4122)
- `ISO-8601` -- формат даты/времени (например, `2025-02-20T14:00:00Z`)
- `Decimal` -- десятичное число с фиксированной точностью (для финансов)
- `Enum` -- перечисление допустимых значений
- `String(N)` -- строка с максимальной длиной N

Все схемы регистрируются в Schema Registry интеграционного домена. Совместимость -- BACKWARD по умолчанию.

---

## 1. Пациентский домен

| Событие | Контекст-источник | Подписчики | Семантика | Минимальный контракт (поля) |
|---|---|---|---|---|
| **ПациентЗарегистрирован** (PatientRegistered) | Пациентский | Финансовый (создание платёжного профиля), Аналитический (анонимизированная демография), Интеграционный (синхронизация с DWH) | Новый пациент зарегистрирован в системе. Публикуется однократно при первичной регистрации. | `patientId: UUID`, `fullName: String(200)`, `birthDate: ISO-8601 (date)`, `gender: Enum(MALE, FEMALE)`, `snils: String(11)`, `omsPolicyNumber: String(16)`, `registeredAt: ISO-8601`, `clinicId: UUID` |
| **ЗаписьНаПриёмСоздана** (AppointmentCreated) | Пациентский | Клинический (подготовка визита), HR (проверка доступности врача), Финансовый (предварительная калькуляция) | Пациент записан на приём к врачу. Содержит дату, время и тип визита. | `appointmentId: UUID`, `patientId: UUID`, `doctorId: UUID`, `clinicId: UUID`, `scheduledAt: ISO-8601`, `duration: String (ISO-8601 duration)`, `appointmentType: Enum(PRIMARY, FOLLOW_UP, EMERGENCY)`, `createdAt: ISO-8601` |
| **ЗаписьНаПриёмОтменена** (AppointmentCancelled) | Пациентский | Клинический (освобождение слота), HR (обновление загрузки врача), Финансовый (отмена предварительного счёта) | Запись на приём отменена пациентом или оператором. | `appointmentId: UUID`, `patientId: UUID`, `doctorId: UUID`, `cancelledAt: ISO-8601`, `reason: String(500)`, `cancelledBy: Enum(PATIENT, OPERATOR, SYSTEM)` |
| **СогласиеПодписано** (ConsentSigned) | Пациентский | Клинический (разрешение на мед. вмешательства), Аналитический (разрешение на использование анонимизированных данных) | Пациент подписал согласие определённого типа. Без этого события ряд операций блокируется. | `consentId: UUID`, `patientId: UUID`, `consentType: Enum(PD_PROCESSING, MEDICAL_INTERVENTION, DATA_SHARING)`, `signedAt: ISO-8601`, `validUntil: ISO-8601`, `signatureMethod: Enum(ELECTRONIC, PAPER_SCAN, ESIA)` |
| **СогласиеОтозвано** (ConsentRevoked) | Пациентский | Клинический (ограничение доступа), Аналитический (удаление из выборок), Интеграционный (уведомление legacy) | Пациент отозвал ранее данное согласие. Требует немедленной реакции всех подписчиков. | `consentId: UUID`, `patientId: UUID`, `consentType: Enum(PD_PROCESSING, MEDICAL_INTERVENTION, DATA_SHARING)`, `revokedAt: ISO-8601`, `reason: String(500)` |

---

## 2. Клинический домен

| Событие | Контекст-источник | Подписчики | Семантика | Минимальный контракт (поля) |
|---|---|---|---|---|
| **ДиагнозПоставлен** (DiagnosisMade) | Клинический | Финансовый (биллинг за визит), ИИ-диагностика (обратная связь для обучения моделей, без ПДн) | Врач зафиксировал диагноз в медкарте пациента. Содержит код МКБ-10, но не содержит деталей медицинской карты. | `recordId: UUID`, `patientId: UUID`, `doctorId: UUID`, `diagnosisCode: String(10) (МКБ-10)`, `diagnosisDescription: String(500)`, `severity: Enum(MILD, MODERATE, SEVERE)`, `diagnosedAt: ISO-8601` |
| **ЛечениеНазначено** (TreatmentPrescribed) | Клинический | Инвентаризация (резервирование/списание материалов), Финансовый (расчёт стоимости лечения) | Врач назначил курс лечения, включающий медикаменты и/или процедуры. | `prescriptionId: UUID`, `patientId: UUID`, `doctorId: UUID`, `recordId: UUID`, `medications: Array<{name: String, dosage: String, frequency: String, durationDays: Int}>`, `procedures: Array<{code: String, name: String, quantity: Int}>`, `prescribedAt: ISO-8601` |
| **ИсследованиеПроведено** (ExaminationCompleted) | Клинический | ИИ-диагностика (автоматический запуск инференса для визуализаций), Финансовый (биллинг за исследование) | Исследование (лабораторное, инструментальное, визуализация) завершено и результаты загружены. | `examinationId: UUID`, `patientId: UUID`, `doctorId: UUID`, `examType: Enum(LAB, INSTRUMENTAL, IMAGING)`, `resultRef: String (URI на результат)`, `resultFormat: Enum(DICOM, PDF, HL7_FHIR)`, `completedAt: ISO-8601` |
| **ВизитЗавершён** (VisitCompleted) | Клинический | Финансовый (финализация счёта), Пациентский (обновление истории визитов) | Врачебный приём завершён, все данные внесены. | `visitId: UUID`, `appointmentId: UUID`, `patientId: UUID`, `doctorId: UUID`, `services: Array<{code: String, name: String}>`, `completedAt: ISO-8601` |

---

## 3. Финансовый домен

| Событие | Контекст-источник | Подписчики | Семантика | Минимальный контракт (поля) |
|---|---|---|---|---|
| **СчётВыставлен** (InvoiceIssued) | Финансовый | Банковский (инициация платежа, предложение кредита), Пациентский (уведомление пациента), Аналитический (финансовые метрики) | Счёт за оказанные медицинские услуги выставлен пациенту. | `invoiceId: UUID`, `patientId: UUID`, `lineItems: Array<{serviceCode: String, serviceName: String, quantity: Int, unitPrice: Decimal, vatRate: Decimal}>`, `totalAmount: Decimal`, `currency: String(3) (ISO 4217)`, `issuedAt: ISO-8601`, `dueDate: ISO-8601 (date)` |
| **ОплатаПолучена** (PaymentReceived) | Финансовый | Банковский (обновление баланса счёта), Пациентский (подтверждение оплаты), Аналитический (кассовые метрики) | Оплата по счёту получена и подтверждена. | `paymentId: UUID`, `invoiceId: UUID`, `patientId: UUID`, `amount: Decimal`, `currency: String(3)`, `paymentMethod: Enum(CARD, CASH, BANK_TRANSFER, CREDIT, INSURANCE)`, `transactionRef: String`, `receivedAt: ISO-8601` |
| **СтраховаяЗаявкаОтправлена** (InsuranceClaimSubmitted) | Финансовый | Аналитический (метрики по страховым возмещениям), Интеграционный (передача в ОМС/ДМС систему) | Заявка на возмещение стоимости услуг направлена в страховую компанию. | `claimId: UUID`, `invoiceId: UUID`, `patientId: UUID`, `insurerCode: String(10)`, `policyNumber: String(20)`, `claimItems: Array<{serviceCode: String, quantity: Int, amount: Decimal}>`, `totalClaimAmount: Decimal`, `submittedAt: ISO-8601` |
| **СтраховаяЗаявкаОбработана** (InsuranceClaimProcessed) | Финансовый | Аналитический (статистика одобрений/отказов), Пациентский (уведомление о результате) | Получен ответ от страховой компании по заявке. | `claimId: UUID`, `invoiceId: UUID`, `status: Enum(APPROVED, PARTIALLY_APPROVED, REJECTED)`, `approvedAmount: Decimal`, `rejectionReason: String(500)`, `processedAt: ISO-8601` |
| **ВозвратОформлен** (RefundIssued) | Финансовый | Банковский (возврат средств), Аналитический (метрики возвратов) | Возврат денежных средств пациенту. | `refundId: UUID`, `paymentId: UUID`, `invoiceId: UUID`, `amount: Decimal`, `reason: String(500)`, `refundedAt: ISO-8601` |

---

## 4. Банковский домен

| Событие | Контекст-источник | Подписчики | Семантика | Минимальный контракт (поля) |
|---|---|---|---|---|
| **КредитныйДоговорСоздан** (CreditAgreementCreated) | Банковский | Финансовый (обновление статуса оплаты счёта), Аналитический (кредитный портфель), Интеграционный (отчётность ЦБ) | Кредитный договор на оплату медицинских услуг (или иной) оформлен и активирован. | `creditId: UUID`, `contractNumber: String(20)`, `clientId: UUID`, `amount: Decimal`, `currency: String(3)`, `interestRate: Decimal`, `termMonths: Int`, `purpose: Enum(MEDICAL_TREATMENT, GENERAL, EQUIPMENT)`, `paymentSchedule: Array<{date: ISO-8601, amount: Decimal}>`, `createdAt: ISO-8601` |
| **ТранзакцияПроведена** (TransactionProcessed) | Банковский | Финансовый (подтверждение платежа), Аналитический (транзакционные метрики), Интеграционный (AML-мониторинг, отчётность ЦБ) | Банковская транзакция (перевод, списание, зачисление) успешно проведена. | `transactionId: UUID`, `sourceAccountId: UUID`, `targetAccountId: UUID`, `amount: Decimal`, `currency: String(3)`, `type: Enum(TRANSFER, DEBIT, CREDIT, FEE)`, `status: Enum(COMPLETED, REVERSED)`, `description: String(500)`, `processedAt: ISO-8601` |
| **СкоринговыйОтчётСформирован** (ScoringReportGenerated) | Банковский | Аналитический (скоринг-статистика), Интеграционный (при необходимости запрос в БКИ) | Завершена оценка кредитоспособности клиента. | `scoringId: UUID`, `clientId: UUID`, `score: Int (0-1000)`, `riskLevel: Enum(LOW, MEDIUM, HIGH, CRITICAL)`, `maxApprovedAmount: Decimal`, `factors: Array<{name: String, impact: Enum(POSITIVE, NEGATIVE), weight: Decimal}>`, `validUntil: ISO-8601`, `generatedAt: ISO-8601` |
| **ПодозрительнаяАктивностьОбнаружена** (SuspiciousActivityDetected) | Банковский | Интеграционный (уведомление ЦБ, 115-ФЗ), Аналитический (AML-метрики) | Обнаружена активность, подпадающая под критерии 115-ФЗ (противодействие отмыванию). | `alertId: UUID`, `clientId: UUID`, `transactionIds: Array<UUID>`, `alertType: Enum(LARGE_SUM, SUSPICIOUS_PATTERN, SANCTION_HIT)`, `description: String(1000)`, `detectedAt: ISO-8601`, `severity: Enum(WARNING, CRITICAL)` |
| **КредитныйПлатёжПросрочен** (CreditPaymentOverdue) | Банковский | Финансовый (пересчёт задолженности), Аналитический (метрики просрочки), Пациентский (уведомление) | Очередной платёж по кредитному договору не поступил в срок. | `creditId: UUID`, `contractNumber: String(20)`, `clientId: UUID`, `scheduledDate: ISO-8601 (date)`, `expectedAmount: Decimal`, `daysOverdue: Int`, `detectedAt: ISO-8601` |

---

## 5. ИИ-диагностика

| Событие | Контекст-источник | Подписчики | Семантика | Минимальный контракт (поля) |
|---|---|---|---|---|
| **ИИДиагностикаЗавершена** (AIDiagnosticsCompleted) | ИИ-диагностика | Клинический (результат для подтверждения врачом), Аналитический (метрики инференсов, без мед. данных) | ИИ-модель завершила анализ медицинского исследования и сформировала результат. | `sessionId: UUID`, `examinationId: UUID`, `modelId: UUID`, `modelVersion: String(20)`, `confidenceScore: Decimal (0.0-1.0)`, `findings: Array<{type: String, description: String, probability: Decimal}>`, `processingTimeMs: Int`, `completedAt: ISO-8601` |
| **МодельОбновлена** (ModelUpdated) | ИИ-диагностика | Аналитический (метрики моделей), Интеграционный (аудит) | Новая версия ML-модели развёрнута в продакшн. | `modelId: UUID`, `modelName: String(100)`, `previousVersion: String(20)`, `newVersion: String(20)`, `metrics: {accuracy: Decimal, f1Score: Decimal, aucRoc: Decimal}`, `deployedAt: ISO-8601`, `deployedBy: UUID` |
| **АномалияОбнаружена** (AnomalyDetected) | ИИ-диагностика | Клинический (срочное уведомление врача), Пациентский (уведомление о необходимости визита) | ИИ обнаружила аномалию, требующую немедленного внимания (например, подозрение на злокачественное образование). | `sessionId: UUID`, `examinationId: UUID`, `anomalyType: String(100)`, `severity: Enum(LOW, MEDIUM, HIGH, CRITICAL)`, `description: String(1000)`, `confidenceScore: Decimal`, `detectedAt: ISO-8601`, `requiresUrgentReview: Boolean` |
| **ИнференсОтклонён** (InferenceRejected) | ИИ-диагностика | Клинический (уведомление о невозможности ИИ-анализа), Аналитический (метрики отказов) | ИИ-модель не смогла обработать входные данные (плохое качество, неподдерживаемый формат). | `sessionId: UUID`, `examinationId: UUID`, `modelId: UUID`, `rejectionReason: Enum(LOW_QUALITY, UNSUPPORTED_FORMAT, MODEL_ERROR, TIMEOUT)`, `details: String(500)`, `rejectedAt: ISO-8601` |

---

## 6. HR / Персонал

| Событие | Контекст-источник | Подписчики | Семантика | Минимальный контракт (поля) |
|---|---|---|---|---|
| **СотрудникНанят** (EmployeeHired) | HR | Финансовый (создание зарплатного профиля), Аналитический (HR-метрики), Интеграционный (синхронизация с DWH) | Новый сотрудник принят на работу в одно из подразделений компании. | `employeeId: UUID`, `tabNumber: String(20)`, `fullName: String(200)`, `position: String(100)`, `department: String(100)`, `division: Enum(HQ, CLINICS, AI_COMPANY, FINTECH)`, `hiredAt: ISO-8601`, `credentials: Array<{type: String, speciality: String, validUntil: ISO-8601}>` |
| **СотрудникУволен** (EmployeeDismissed) | HR | Финансовый (закрытие зарплатного профиля), Клинический (перераспределение пациентов), Аналитический (HR-метрики) | Сотрудник покинул компанию. Все текущие назначения должны быть перераспределены. | `employeeId: UUID`, `tabNumber: String(20)`, `division: Enum(HQ, CLINICS, AI_COMPANY, FINTECH)`, `dismissedAt: ISO-8601`, `reason: Enum(VOLUNTARY, INVOLUNTARY, RETIREMENT, CONTRACT_END)` |
| **ГрафикОбновлён** (ScheduleUpdated) | HR | Пациентский (обновление доступных слотов для записи), Клинический (актуализация расписания врачей) | График смен сотрудников клиники изменён. Влияет на доступность врачей для записи пациентов. | `scheduleId: UUID`, `clinicId: UUID`, `period: String (YYYY-MM)`, `changes: Array<{employeeId: UUID, date: ISO-8601 (date), shiftStart: String (HH:mm), shiftEnd: String (HH:mm), changeType: Enum(ADDED, REMOVED, MODIFIED)}>`, `updatedAt: ISO-8601`, `updatedBy: UUID` |
| **КвалификацияОбновлена** (CredentialUpdated) | HR | Клинический (проверка права на определённые виды деятельности), Аналитический (метрики кадрового потенциала) | Обновлена информация о квалификации или сертификате сотрудника. | `employeeId: UUID`, `credentialType: String(50)`, `speciality: String(100)`, `previousValidUntil: ISO-8601`, `newValidUntil: ISO-8601`, `updatedAt: ISO-8601` |

---

## 7. Инвентаризация

| Событие | Контекст-источник | Подписчики | Семантика | Минимальный контракт (поля) |
|---|---|---|---|---|
| **ТоварПолучен** (ItemReceived) | Инвентаризация | Финансовый (оприходование и оплата), Аналитический (складские метрики) | Товар (медикамент, расходник, оборудование) принят на склад от поставщика. | `stockItemId: UUID`, `orderId: UUID`, `itemName: String(200)`, `category: Enum(MEDICATION, CONSUMABLE, EQUIPMENT)`, `sku: String(50)`, `quantity: Int`, `unit: String(20)`, `batchNumber: String(50)`, `expirationDate: ISO-8601 (date, nullable)`, `receivedAt: ISO-8601`, `warehouseId: UUID` |
| **ИнвентаризацияЗавершена** (InventoryCompleted) | Инвентаризация | Финансовый (корректировка учёта), Аналитический (отчёт по расхождениям) | Процесс инвентаризации завершён, зафиксированы расхождения. | `checkId: UUID`, `warehouseId: UUID`, `totalItems: Int`, `discrepancies: Array<{stockItemId: UUID, expected: Int, actual: Int, difference: Int}>`, `totalDiscrepancyValue: Decimal`, `completedAt: ISO-8601`, `conductedBy: UUID` |
| **ЗаказСоздан** (OrderCreated) | Инвентаризация | Финансовый (планирование расходов), Аналитический (закупочные метрики) | Заказ на закупку создан и направлен поставщику. | `orderId: UUID`, `supplierId: UUID`, `orderItems: Array<{sku: String, itemName: String, quantity: Int, unitPrice: Decimal}>`, `totalAmount: Decimal`, `currency: String(3)`, `expectedDeliveryDate: ISO-8601 (date)`, `createdAt: ISO-8601`, `createdBy: UUID` |
| **НизкийОстаток** (LowStockDetected) | Инвентаризация | Аналитический (оповещения), HR (уведомление ответственного) | Остаток позиции на складе достиг или опустился ниже минимального порога. | `stockItemId: UUID`, `itemName: String(200)`, `sku: String(50)`, `currentQuantity: Int`, `minThreshold: Int`, `warehouseId: UUID`, `detectedAt: ISO-8601` |
| **ПрепаратПросрочен** (MedicationExpired) | Инвентаризация | Финансовый (списание), Аналитический (метрики потерь) | Партия медикамента достигла срока годности и заблокирована. | `stockItemId: UUID`, `itemName: String(200)`, `batchNumber: String(50)`, `quantity: Int`, `expirationDate: ISO-8601 (date)`, `blockedAt: ISO-8601`, `warehouseId: UUID` |

---

## 8. Аналитический домен

| Событие | Контекст-источник | Подписчики | Семантика | Минимальный контракт (поля) |
|---|---|---|---|---|
| **ДатаПродуктОпубликован** (DataProductPublished) | Аналитический | Интеграционный (регистрация в каталоге), все домены-потребители | Новый дата-продукт опубликован и доступен для потребления через Data Mesh. | `dataProductId: UUID`, `name: String(200)`, `ownerDomain: String(50)`, `schemaVersion: String(10)`, `sla: {freshnessMinutes: Int, availabilityPercent: Decimal}`, `accessPolicy: Enum(PUBLIC, RESTRICTED, CONFIDENTIAL)`, `publishedAt: ISO-8601` |
| **ОтчётСформирован** (ReportGenerated) | Аналитический | Интеграционный (для внешних систем), Пациентский (уведомление, если отчёт для пациента) | Аналитический отчёт сформирован по запросу или по расписанию. | `reportId: UUID`, `reportType: String(100)`, `requestedBy: UUID`, `parameters: Map<String, String>`, `format: Enum(PDF, XLSX, CSV, PARQUET)`, `generatedAt: ISO-8601`, `storageRef: String (URI)` |

---

## 9. Интеграционный домен

| Событие | Контекст-источник | Подписчики | Семантика | Минимальный контракт (поля) |
|---|---|---|---|---|
| **LegacySyncЗавершена** (LegacySyncCompleted) | Интеграционный | Аналитический (метрики синхронизации), домен-получатель | Порция данных из legacy-системы (DWH SQL Server 2008) успешно синхронизирована в целевой домен. | `syncId: UUID`, `bridgeId: UUID`, `sourceSystem: Enum(DWH_SQL2008, POWERBUILDER, APACHE_CAMEL)`, `targetDomain: String(50)`, `recordsProcessed: Int`, `recordsFailed: Int`, `syncedAt: ISO-8601`, `durationMs: Int` |
| **LegacySyncОшибка** (LegacySyncFailed) | Интеграционный | Аналитический (алертинг), HR (уведомление ответственного инженера) | Синхронизация с legacy-системой завершилась ошибкой. Требуется ручное вмешательство или повтор. | `syncId: UUID`, `bridgeId: UUID`, `sourceSystem: Enum(DWH_SQL2008, POWERBUILDER, APACHE_CAMEL)`, `targetDomain: String(50)`, `errorCode: String(20)`, `errorMessage: String(1000)`, `failedAt: ISO-8601`, `retryCount: Int` |
| **СхемаОбновлена** (SchemaUpdated) | Интеграционный | Все домены-подписчики обновлённой схемы | Схема доменного события обновлена в Schema Registry. Подписчики должны адаптировать десериализаторы. | `schemaId: UUID`, `eventType: String(100)`, `previousVersion: Int`, `newVersion: Int`, `compatibilityLevel: Enum(BACKWARD, FORWARD, FULL)`, `updatedAt: ISO-8601` |

---

## Сводная матрица подписок

В таблице ниже отражено, какие домены подписаны на события каких доменов.

| Домен-источник \ Подписчик | Пациентский | Клинический | Финансовый | Банковский | ИИ-диагностика | HR | Инвентаризация | Аналитический | Интеграционный |
|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| **Пациентский** | -- | + | + | | | + | | + | + |
| **Клинический** | + | -- | + | | + | | + | | |
| **Финансовый** | + | | -- | + | | | | + | + |
| **Банковский** | + | | + | -- | | | | + | + |
| **ИИ-диагностика** | + | + | | | -- | | | + | |
| **HR** | + | + | + | | | -- | | + | + |
| **Инвентаризация** | | | + | | | + | -- | + | |
| **Аналитический** | | | | | | | | -- | + |
| **Интеграционный** | | | | | | + | | + | -- |

Обозначения: `+` -- домен-подписчик потребляет хотя бы одно событие из домена-источника; `--` -- сам домен.
