# Event Management System

Релационна база данни за управление на събития, места, места за сядане, билети и поръчки.
Проектът е разработен като част от курс в Технически университет – София.

## Съдържание

1. [Описание](#описание)
2. [Функционалности](#функционалности)
3. [Технологии и СУБД](#технологии-и-субд)
4. [Структура на проекта](#структура-на-проекта)
5. [Инсталация](#инсталация)
6. [Модел на данните](#модел-на-данните)
7. [Речник на данните](#речник-на-данните)
8. [Бизнес правила и ограничения](#бизнес-правила-и-ограничения)
9. [Тригери](#тригери)
10. [Съхранени процедури](#съхранени-процедури)
11. [Индекси](#индекси)
12. [Примерни данни](#примерни-данни)
13. [Тестване](#тестване)
14. [Таблични пространства и параметри](#таблични-пространства-и-параметри)
15. [Известни особености](#известни-особености)

## Описание

Event Management System е база данни, която обслужва пълния цикъл на продажба на билети за събития:
организатори създават събития в определени места (venues), всяко място е разделено на сектори с
конкретни седалки, а потребителите купуват билети за седалки чрез поръчки. Събитията могат да имат
спонсори със сума на спонсорството.

Проектът демонстрира проектиране на база данни, цялостност на данните (първични и външни ключове,
`CHECK` и `UNIQUE` ограничения), тригери, съхранени процедури, транзакции и индекси.

## Функционалности

- Управление на събития, типове събития, организатори и спонсори
- Управление на места, сектори и седалки с контрол на капацитета
- Регистрация на потребители (паролите се съхраняват като SHA-256 хеш)
- Издаване на билети за конкретна седалка и конкретно събитие
- Поръчки със статуси `pending`, `paid`, `cancelled`, `refunded`
- Автоматично преизчисляване на сумата на поръчката
- Автоматични проверки: възрастово ограничение, застъпване на събития, съответствие седалка–място
- Справки: предстоящи събития, търсене, най-продавани събития, приходи, история на покупките

## Технологии и СУБД

- **СУБД:** MySQL 8.0.16+ (Percona Server for MySQL или съвместим). Нужна е версия 8.0.16 или по-нова,
  защото скриптовете използват `CHECK` ограничения и израз като стойност по подразбиране.
- **Storage engine:** InnoDB
- **Кодировка:** `utf8mb4`
- **Инструмент за моделиране:** MySQL Workbench (ER диаграми, DDL, изпълнение на заявки)
- **Език:** SQL (DDL, DML, stored procedures, triggers)

Сравнение на разгледаните СУБД и аргументите за избора е в
[`DBMS, tablespaces and parameters.txt`](DBMS%2C%20tablespaces%20and%20parameters.txt).

## Структура на проекта

| Файл / папка | Съдържание |
|--------------|------------|
| `Database_tables_keys.sql` | Създава базата `Event_Management_System`, таблиците, ключовете и ограниченията |
| `initial_data.sql` | Начални (примерни) данни за всички таблици |
| `database_objects/ems_triggers.sql` | 9 тригера за валидация и автоматични изчисления |
| `database_objects/ems_procedures.sql` | 6 справочни съхранени процедури |
| `database_objects/ems_procedures_with_transactions.sql` | Процедура с транзакция (`add_ticket_to_order`) |
| `database_objects/ems_index.sql` | 7 индекса за по-бързо търсене |
| `testing/` | Тестови сценарии и проверочни заявки |
| `Diagram/` | ER диаграма (`ems-diagram.png`) |
| `DBMS, tablespaces and parameters.txt` | Избор на СУБД, таблични пространства и параметри |

> Имената на файловете в `database_objects` са подравнени с имената на скриптовете. Ако в
> хранилището са именувани различно, коригирайте таблицата.

## Инсталация

**Изисквания:** MySQL 8.0.16+ или Percona Server, клиент (MySQL Workbench, `mysql` CLI).

Изпълнявайте скриптовете в следния ред:

1. `Database_tables_keys.sql` – създава базата и таблиците
2. `initial_data.sql` – зарежда примерните данни
3. `database_objects/ems_index.sql` – създава индексите
4. `database_objects/ems_triggers.sql` – създава тригерите
5. `database_objects/ems_procedures.sql` – създава справочните процедури
6. `database_objects/ems_procedures_with_transactions.sql` – създава процедурата с транзакция
7. Скриптовете от `testing/` – за проверка

С командния ред:

```bash
mysql -u root -p < Database_tables_keys.sql
mysql -u root -p < initial_data.sql
mysql -u root -p < database_objects/ems_index.sql
mysql -u root -p < database_objects/ems_triggers.sql
mysql -u root -p < database_objects/ems_procedures.sql
mysql -u root -p < database_objects/ems_procedures_with_transactions.sql
```

> **Важно:** зареждайте `initial_data.sql` **преди** тригерите. Файлът вмъква редове в `order_items`,
> а тригерите за обща сума биха добавили допълнително към вече зададените стойности на `orders.total`.

## Модел на данните

![ER диаграма](Diagram/ems-diagram.png)

```mermaid
erDiagram
    venues ||--o{ sectors : "има"
    sectors ||--o{ seats : "съдържа"
    venues ||--o{ events : "приема"
    organisers ||--o{ events : "организира"
    event_types ||--o{ events : "класифицира"
    events ||--o{ events_sponsors : "се спонсорира"
    sponsors ||--o{ events_sponsors : "спонсорира"
    events ||--o{ tickets : "има"
    seats ||--o{ tickets : "се продава като"
    users ||--o{ orders : "прави"
    orders ||--o{ order_items : "съдържа"
    tickets ||--o| order_items : "се включва в"
```

### Връзки между таблиците

| Връзка | Тип | Реализация |
|--------|-----|------------|
| Място → Сектори | 1:N | `sectors.venue_id` |
| Сектор → Седалки | 1:N | `seats.sector_id` |
| Място → Събития | 1:N | `events.venue_id` |
| Организатор → Събития | 1:N | `events.org_id` |
| Тип събитие → Събития | 1:N | `events.type_id` |
| Събития ↔ Спонсори | M:N | свързваща таблица `events_sponsors` |
| Събитие → Билети | 1:N | `tickets.event_id` |
| Седалка → Билети | 1:N | `tickets.seat_id` (една седалка е различен билет за всяко събитие) |
| Потребител → Поръчки | 1:N | `orders.user_id` |
| Поръчка → Елементи | 1:N | `order_items.order_id` |
| Билет → Елемент на поръчка | 1:0..1 | `order_items.ticket_id` е `UNIQUE` |

Всички външни ключове използват `ON DELETE CASCADE` и `ON UPDATE CASCADE`.

## Речник на данните

### `event_types`
| Колона | Тип | Ограничения | Описание |
|--------|-----|-------------|----------|
| id | CHAR(3) | PK | Код на типа (напр. `CUL`, `SPO`) |
| name | VARCHAR(50) | NOT NULL, UNIQUE | Име на типа |

### `organisers`
| Колона | Тип | Ограничения | Описание |
|--------|-----|-------------|----------|
| id | INT | PK, AUTO_INCREMENT | |
| name | VARCHAR(50) | NOT NULL | Име на организатора |
| email | VARCHAR(30) | NOT NULL, UNIQUE | |
| phone_num | VARCHAR(20) | | Незадължителен |

### `sponsors`
| Колона | Тип | Ограничения | Описание |
|--------|-----|-------------|----------|
| id | INT | PK, AUTO_INCREMENT | |
| name | VARCHAR(50) | NOT NULL | Име на спонсора |
| email | VARCHAR(30) | NOT NULL, UNIQUE | |
| phone_num | VARCHAR(20) | | Незадължителен |

### `users`
| Колона | Тип | Ограничения | Описание |
|--------|-----|-------------|----------|
| id | INT | PK, AUTO_INCREMENT | |
| first_name | VARCHAR(30) | NOT NULL | |
| last_name | VARCHAR(30) | NOT NULL | |
| birthdate | DATE | NOT NULL, CHECK `> '1900-01-01'` | Използва се за проверка на възрастта |
| email | VARCHAR(30) | NOT NULL, UNIQUE | |
| phone_num | VARCHAR(20) | | Незадължителен |
| username | VARCHAR(30) | NOT NULL, UNIQUE | |
| password | VARCHAR(255) | NOT NULL | SHA-256 хеш |
| gender | CHAR(1) | CHECK `IN ('F','M','O')` | Незадължителен |

### `venues`
| Колона | Тип | Ограничения | Описание |
|--------|-----|-------------|----------|
| id | INT | PK, AUTO_INCREMENT | |
| name | VARCHAR(40) | NOT NULL | |
| city | VARCHAR(30) | NOT NULL | |
| address | VARCHAR(50) | NOT NULL | |

### `sectors`
| Колона | Тип | Ограничения | Описание |
|--------|-----|-------------|----------|
| id | INT | PK, AUTO_INCREMENT | |
| venue_id | INT | FK → venues, NOT NULL | |
| name | VARCHAR(50) | NOT NULL | Напр. „VIP Lounge“ |
| cap | INT | NOT NULL, CHECK `> 0` | Максимален брой седалки |

### `seats`
| Колона | Тип | Ограничения | Описание |
|--------|-----|-------------|----------|
| id | INT | PK, AUTO_INCREMENT | |
| sector_id | INT | FK → sectors, NOT NULL | |
| row_num | INT | NOT NULL, CHECK `> 0` | Ред |
| seat_num | INT | NOT NULL, CHECK `> 0` | Номер на седалка |

`UNIQUE (sector_id, row_num, seat_num)` – една физическа седалка не може да се дублира.

### `events`
| Колона | Тип | Ограничения | Описание |
|--------|-----|-------------|----------|
| id | INT | PK, AUTO_INCREMENT | |
| title | VARCHAR(50) | NOT NULL | |
| descr | TEXT | NOT NULL | Описание |
| start_at | DATETIME | NOT NULL | Начало |
| end_at | DATETIME | NOT NULL, CHECK `end_at > start_at` | Край |
| venue_id | INT | FK → venues, NOT NULL | |
| org_id | INT | FK → organisers, NOT NULL | |
| type_id | CHAR(3) | FK → event_types, NOT NULL | |
| min_age | TINYINT | NOT NULL, CHECK `BETWEEN 0 AND 99` | Минимална възраст |

### `events_sponsors`
| Колона | Тип | Ограничения | Описание |
|--------|-----|-------------|----------|
| event_id | INT | PK, FK → events | |
| sponsor_id | INT | PK, FK → sponsors | |
| amount | DECIMAL(10,2) | NOT NULL, CHECK `> 0` | Сума на спонсорството |

### `tickets`
| Колона | Тип | Ограничения | Описание |
|--------|-----|-------------|----------|
| id | INT | PK, AUTO_INCREMENT | |
| event_id | INT | FK → events, NOT NULL | |
| seat_id | INT | FK → seats, NOT NULL | |
| price | DECIMAL(10,2) | NOT NULL, CHECK `> 0` | |

`UNIQUE (event_id, seat_id)` – една седалка не може да се продаде два пъти за едно и също събитие.

### `orders`
| Колона | Тип | Ограничения | Описание |
|--------|-----|-------------|----------|
| id | INT | PK, AUTO_INCREMENT | |
| user_id | INT | FK → users, NOT NULL | |
| status | ENUM | NOT NULL, по подразбиране `pending` | `pending`, `paid`, `cancelled`, `refunded` |
| created_at | DATETIME | NOT NULL, по подразбиране `CURRENT_TIMESTAMP` | |
| total | DECIMAL(10,2) | NOT NULL, CHECK `> 0` | Обща сума |

### `order_items`
| Колона | Тип | Ограничения | Описание |
|--------|-----|-------------|----------|
| id | INT | PK, AUTO_INCREMENT | |
| order_id | INT | FK → orders, NOT NULL | |
| ticket_id | INT | FK → tickets, NOT NULL, UNIQUE | Един билет може да е само в една поръчка |

## Бизнес правила и ограничения

| Правило | Как се гарантира |
|---------|------------------|
| Събитието завършва след като започне | `CHECK (end_at > start_at)` |
| Седалката не се дублира в сектор | `UNIQUE (sector_id, row_num, seat_num)` |
| Няма двойна продажба на седалка за събитие | `UNIQUE (event_id, seat_id)` в `tickets` |
| Билетът е в най-много една поръчка | `UNIQUE (ticket_id)` в `order_items` |
| Всички суми и цени са положителни | `CHECK` в `orders`, `tickets`, `events_sponsors` |
| Билети само към поръчка в статус `pending` | тригер `trg_validate_order_item_insert` и процедура `add_ticket_to_order` |
| Няма покупка за започнало събитие | тригер `trg_validate_order_item_insert` |
| Спазване на минималната възраст | тригер `trg_validate_order_item_insert` |
| Седалката е от мястото на събитието | тригери `trg_validate_ticket_venue_*` |
| Няма застъпване на събития в едно място | тригери `trg_prevent_event_overlap_*` |
| Седалките в сектор не надвишават капацитета | тригер `trg_check_sector_capacity` |

## Тригери

Файл: `database_objects/ems_triggers.sql`

| Тригер | Таблица | Момент | Описание |
|--------|---------|--------|----------|
| `trg_validate_order_item_insert` | order_items | BEFORE INSERT | Проверява дали поръчката е `pending`, дали събитието не е започнало и дали възрастта на потребителя към началото на събитието е поне `min_age` |
| `trg_lock_finalized_order_delete` | order_items | BEFORE DELETE | Забранява премахване на билети от поръчка, която не е `pending` |
| `trg_update_order_total_insert` | order_items | AFTER INSERT | Добавя цената на билета към `orders.total` |
| `trg_update_order_total_delete` | order_items | AFTER DELETE | Изважда цената на билета от `orders.total` (не по-малко от 0) |
| `trg_validate_ticket_venue_insert` | tickets | BEFORE INSERT | Седалката трябва да е от мястото на събитието |
| `trg_validate_ticket_venue_update` | tickets | BEFORE UPDATE | Същата проверка при смяна на събитие или седалка |
| `trg_prevent_event_overlap_insert` | events | BEFORE INSERT | Забранява застъпване на времеви интервали в едно място |
| `trg_prevent_event_overlap_update` | events | BEFORE UPDATE | Същото при промяна, като изключва самото събитие |
| `trg_check_sector_capacity` | seats | BEFORE INSERT | Не позволява броят седалки да надвиши `sectors.cap` |

Грешките се връщат чрез `SIGNAL SQLSTATE '45000'` със съобщение на английски.

## Съхранени процедури

### Справки – `database_objects/ems_procedures.sql`

| Процедура | Параметри | Описание |
|-----------|-----------|----------|
| `usp_get_upcoming_events()` | – | Всички бъдещи събития с тип, организатор, място и град, подредени по начало |
| `usp_get_events_by_type(p_type_id)` | код на тип (`CHAR(3)`) | Събития от даден тип; грешка, ако типът не съществува |
| `usp_search_events(p_title)` | част от заглавие | Търсене по заглавие с `LIKE`; грешка при празен вход или без резултат |
| `usp_get_best_selling_events(p_limit)` | брой резултати | Най-продавани събития (само `paid` поръчки): продадени билети и приходи |
| `usp_get_event_revenue(p_event_id)` | ID на събитие | Продадени билети и приход за едно събитие (само `paid` поръчки) |
| `usp_get_user_purchase_history(p_user_id)` | ID на потребител | Всички поръчки на потребителя със събитие, сектор, ред и място |

### Транзакционна процедура – `database_objects/ems_procedures_with_transactions.sql`

**`add_ticket_to_order(p_order_id, p_ticket_id)`**

1. Стартира транзакция (`START TRANSACTION`).
2. Заключва реда на поръчката с `SELECT ... FOR UPDATE`.
3. Връща грешка `Order not found`, ако поръчката не съществува, и `Order is not pending`, ако статусът не е `pending`.
4. Вмъква реда в `order_items` (тригерите валидират и обновяват сумата).
5. `COMMIT`. При всяка грешка (`SQLEXCEPTION`) се прави `ROLLBACK` и грешката се връща отново чрез `RESIGNAL`.

Пример:

```sql
CALL usp_get_upcoming_events();
CALL usp_get_events_by_type('CUL');
CALL usp_search_events('Jazz');
CALL usp_get_best_selling_events(5);
CALL usp_get_event_revenue(1);
CALL usp_get_user_purchase_history(1);
CALL add_ticket_to_order(3, 2);
```

## Индекси

Файл: `database_objects/ems_index.sql`

| Индекс | Таблица | Колони | Цел |
|--------|---------|--------|-----|
| `idx_events_venue_dates` | events | venue_id, start_at, end_at | Събития по място и дати (и проверката за застъпване) |
| `idx_events_dates` | events | start_at, end_at | Търсене по период |
| `idx_events_title` | events | title | Търсене по заглавие |
| `idx_venues_city` | venues | city | Места по град |
| `idx_orders_status_date` | orders | status, created_at | Филтриране на поръчки по статус и дата |
| `idx_tickets_event_price` | tickets | event_id, price | Билети по събитие, сортирани по цена |
| `idx_users_fullname` | users | last_name, first_name | Търсене на потребители по имена |

## Примерни данни

`initial_data.sql` зарежда:

| Таблица | Брой редове |
|---------|-------------|
| event_types | 5 (`CUL`, `SPO`, `COR`, `EDU`, `OTH`) |
| sponsors | 15 |
| organisers | 15 |
| users | 15 |
| venues | 10 (София, Пловдив, Варна, Бургас, Русе, Стара Загора, Казанлък) |
| sectors | 28 |
| seats | 30 (за първите 5 сектора) |
| orders | 15 |
| events | 15 (от февруари до октомври 2027) |
| events_sponsors | 25 |
| tickets | 22 |
| order_items | 4 |

Паролите на примерните потребители се хешират със `SHA2(..., 256)`.

## Тестване

Тестовите сценарии са в папка `testing/`. Препоръчителни проверки:

| Какво се проверява | Очакван резултат |
|--------------------|------------------|
| Добавяне на билет към поръчка в статус `paid` | Грешка: *Cannot add tickets to an order that is not in pending status.* |
| Покупка на билет за започнало събитие | Грешка: *Cannot purchase a ticket for an event that has already started or ended.* |
| Потребител под минималната възраст | Грешка: *User does not meet the minimum age requirement for this event.* |
| Билет със седалка от друго място | Грешка: *Selected seat does not belong to the venue hosting the event.* |
| Събитие в заето място по същото време | Грешка: *Another event is already scheduled in this venue during the selected time.* |
| Седалка над капацитета на сектора | Грешка: *Maximum seat capacity for this sector has been reached.* |
| Втори път същия билет в поръчка | Нарушение на `UNIQUE (ticket_id)` |
| `add_ticket_to_order` върху `pending` поръчка | Билетът се добавя, `orders.total` нараства с цената му |
| `add_ticket_to_order` при грешка | `ROLLBACK`, няма промяна в данните |

## Таблични пространства и параметри

Подробно описание: [`DBMS, tablespaces and parameters.txt`](DBMS%2C%20tablespaces%20and%20parameters.txt).

- **Storage engine:** InnoDB; двойната продажба се предотвратява от `UNIQUE(event_id, seat_id)` и
  `UNIQUE(ticket_id)`, а `FOR UPDATE` заключва поръчката по време на транзакцията.
- **Таблични пространства:** `innodb_file_per_table = ON` (отделен `.ibd` файл за таблица);
  при нужда – general tablespaces за групиране на таблици.
- **Кодировка и формат:** `utf8mb4` (кирилица), `ROW_FORMAT=DYNAMIC`.
- **Памет:** `innodb_buffer_pool_size` – колкото по-голяма част от активните данни и индекси е в паметта,
  толкова по-малко дискови операции.
- **Надеждност:** `innodb_flush_log_at_trx_commit = 1` за финансови и билетни операции.

## Известни особености

Наблюденията по-долу не са грешки в схемата, а ограничения, които е добре да са документирани:

1. **`orders.total > 0`.** Ограничението `CHECK (total > 0)` не позволява празна поръчка (с общ сбор 0),
   а тригерът `trg_update_order_total_delete` може да доведе сумата до 0 при изтриване на последния билет.
   Това ще бъде отхвърлено от `CHECK`. Възможни решения: `CHECK (total >= 0)` или изтриване на цялата поръчка.
2. **Примерните поръчки.** Част от поръчките в `initial_data.sql` (напр. `paid`) нямат редове в `order_items`,
   затова техният `total` е зададен ръчно и не отговаря на сума от билети.
3. **Хеширане на пароли.** `SHA2` без сол е подходящо за учебен проект; за реална система се използват
   `bcrypt`/`argon2` на ниво приложение.
4. **Дължина на имейлите.** `email` е `VARCHAR(30)`, което може да е късо за по-дълги адреси.
5. **Проверката за застъпване** на събития е строга: събитие, започващо точно когато предишното
   завършва, е разрешено (`<` и `>`, не `<=`).

