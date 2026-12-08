# Логическая модель БД «Сервисный центр»

## Связи между сущностями

| Связь | Тип | Пояснение |
|---|---|---|
| `client` → `device` | 1 : N | У одного клиента может быть несколько устройств (`device.client_id`) |
| `device` → `order` | 1 : N | По одному устройству может быть несколько заказов в разные даты (`order.device_id`) |
| `employee` → `order` | 1 : N | Один сотрудник — ответственный по многим заказам (`order.employee_id`) |
| `status` → `order` | 1 : N | Справочник статусов, на который ссылается заказ (`order.status_id`) |
| `order` ↔ `service` | M : N через `order_item` | В заказе много услуг, услуга входит во многие заказы |

---

## Таблицы

### `client` — клиенты

| Поле | Тип | Ограничения | Назначение |
|---|---|---|---|
| `client_id` | `int` | **PK** | Суррогатный ключ |
| `full_name` | `varchar(150)` | `NOT NULL` | ФИО клиента |
| `phone` | `varchar(20)` | `NOT NULL`, `UNIQUE` | Телефон |
| `email` | `varchar(120)` | `NULL` | Эл. почта |
| `created_at` | `timestamp` | `NOT NULL DEFAULT now()` | Дата регистрации |

---

### `device` — устройства клиентов

| Поле | Тип | Ограничения | Назначение |
|---|---|---|---|
| `device_id` | `int` | **PK** | Суррогатный ключ |
| `device_type` | `varchar(50)` | `NOT NULL` | Тип устройства |
| `brand` | `varchar(60)` | `NOT NULL` | Производитель |
| `model` | `varchar(80)` | `NOT NULL` | Модель |
| `serial_no` | `varchar(80)` | `NULL`, `UNIQUE` | Серийный номер |
| `notes` | `text` | `NULL` | Примечание |
| `client_id` | `int` | `NOT NULL`, **FK** → `client(client_id)` | Владелец |

---

### `employee` — сотрудники

| Поле | Тип | Ограничения | Назначение |
|---|---|---|---|
| `employee_id` | `int` | **PK** | Суррогатный ключ |
| `full_name` | `varchar(150)` | `NOT NULL` | ФИО |
| `position` | `varchar(60)` | `NOT NULL` | Должность |
| `phone` | `varchar(20)` | `NULL`, `UNIQUE` | Телефон |
| `is_active` | `boolean` | `NOT NULL DEFAULT TRUE` | Работает ли сейчас |

---

### `status` — справочник статусов заказа

| Поле | Тип | Ограничения | Назначение |
|---|---|---|---|
| `status_id` | `smallint` | **PK** | Суррогатный ключ |
| `status_code` | `varchar(20)` | `NOT NULL`, `UNIQUE` | Код статуса |
| `status_name` | `varchar(60)` | `NOT NULL` | Название статуса |

---

### `order` — заказы на ремонт

| Поле | Тип | Ограничения | Назначение |
|---|---|---|---|
| `order_id` | `int` | **PK** | Суррогатный ключ |
| `description` | `text` | `NULL` | Описание неисправности |
| `accepted_at` | `date` | `NOT NULL` | Дата приёма |
| `planned_finish_at` | `date` | `NULL` | Плановая дата завершения |
| `finished_at` | `date` | `NULL` | Фактическая дата завершения |
| `status_id` | `smallint` | `NOT NULL`, **FK** → `status(status_id)` | Статус |
| `employee_id` | `int` | `NOT NULL`, **FK** → `employee(employee_id)` | Ответственный |
| `device_id` | `int` | `NOT NULL`, **FK** → `device(device_id)` | Устройство |

---

### `service` — каталог услуг

| Поле | Тип | Ограничения | Назначение |
|---|---|---|---|
| `service_id` | `int` | **PK** | Суррогатный ключ |
| `service_name` | `varchar(120)` | `NOT NULL`, `UNIQUE` | Наименование |
| `current_price` | `numeric(10,2)` | `NOT NULL` | Текущая стоимость |
| `is_active` | `boolean` | `NOT NULL DEFAULT TRUE` | Доступна ли услуга |

---

### `order_item` — позиции заказа

| Поле | Тип | Ограничения | Назначение |
|---|---|---|---|
| `order_item_id` | `int` | **PK** | Суррогатный ключ |
| `quantity` | `int` | `NOT NULL` | Количество |
| `unit_price` | `numeric(10,2)` | `NOT NULL` | Цена на момент оформления |
| `service_id` | `int` | `NOT NULL`, **FK** → `service(service_id)` | Услуга |
| `order_id` | `int` | `NOT NULL`, **FK** → `order(order_id)` | Заказ |