
CREATE SCHEMA IF NOT EXISTS service_center;
SET search_path TO service_center, public;

DROP TABLE IF EXISTS order_item CASCADE;
DROP TABLE IF EXISTS "order"    CASCADE;
DROP TABLE IF EXISTS service    CASCADE;
DROP TABLE IF EXISTS status     CASCADE;
DROP TABLE IF EXISTS employee   CASCADE;
DROP TABLE IF EXISTS device     CASCADE;
DROP TABLE IF EXISTS client     CASCADE;


CREATE TABLE client (
    client_id   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name   VARCHAR(150) NOT NULL,
    phone       VARCHAR(20)  NOT NULL UNIQUE,
    email       VARCHAR(120) NULL,
    created_at  TIMESTAMP    NOT NULL DEFAULT now()
);

CREATE TABLE device (
    device_id    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    device_type  VARCHAR(50) NOT NULL,
    brand        VARCHAR(60) NOT NULL,
    model        VARCHAR(80) NOT NULL,
    serial_no    VARCHAR(80) NULL UNIQUE,
    notes        TEXT        NULL,
    client_id    INT         NOT NULL,
    CONSTRAINT fk_device_client FOREIGN KEY (client_id) REFERENCES client(client_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_device_brand_not_empty CHECK (length(trim(brand)) > 0),
    CONSTRAINT chk_device_model_not_empty CHECK (length(trim(model)) > 0)
);

CREATE TABLE employee (
    employee_id  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name    VARCHAR(150) NOT NULL,
    position     VARCHAR(60)  NOT NULL,
    phone        VARCHAR(20)  NULL UNIQUE,
    is_active    BOOLEAN      NOT NULL DEFAULT TRUE
);

CREATE TABLE status (
    status_id    SMALLINT    PRIMARY KEY,
    status_code  VARCHAR(20) NOT NULL UNIQUE,
    status_name  VARCHAR(60) NOT NULL
);

CREATE TABLE service (
    service_id     INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    service_name   VARCHAR(120)  NOT NULL UNIQUE,
    current_price  NUMERIC(10,2) NOT NULL,
    is_active      BOOLEAN       NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_service_price_non_negative CHECK (current_price >= 0)
);

CREATE TABLE "order" (
    order_id          INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    description       TEXT     NULL,
    accepted_at       DATE     NOT NULL,
    planned_finish_at DATE     NULL,
    finished_at       DATE     NULL,
    status_id         SMALLINT NOT NULL,
    employee_id       INT      NOT NULL,
    device_id         INT      NOT NULL,
    CONSTRAINT fk_order_status FOREIGN KEY (status_id) REFERENCES status(status_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_order_employee FOREIGN KEY (employee_id) REFERENCES employee(employee_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_order_device FOREIGN KEY (device_id) REFERENCES device(device_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_order_planned_after_accepted CHECK (planned_finish_at IS NULL OR planned_finish_at >= accepted_at),
    CONSTRAINT chk_order_completed_has_finish CHECK ((status_id = 3 AND finished_at IS NOT NULL) OR (status_id <> 3 AND finished_at IS NULL)),
    CONSTRAINT chk_order_finished_after_accepted CHECK (finished_at IS NULL OR finished_at >= accepted_at)
);

CREATE TABLE order_item (
    order_item_id  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    quantity       INT           NOT NULL,
    unit_price     NUMERIC(10,2) NOT NULL,
    service_id     INT           NOT NULL,
    order_id       INT           NOT NULL,
    CONSTRAINT fk_order_item_service FOREIGN KEY (service_id) REFERENCES service(service_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_order_item_order FOREIGN KEY (order_id) REFERENCES "order"(order_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_order_item_quantity_positive CHECK (quantity > 0),
    CONSTRAINT chk_order_item_price_non_negative CHECK (unit_price >= 0),
    CONSTRAINT uq_order_item_order_service UNIQUE (order_id, service_id)
);



INSERT INTO status (status_id, status_code, status_name) VALUES
    (1, 'accepted',    'Принят'),
    (2, 'in_progress', 'Выполняется'),
    (3, 'completed',   'Завершён'),
    (4, 'cancelled',   'Отменён');

INSERT INTO client (full_name, phone, email) VALUES
    ('Иванов Иван Иванович', '+79000000001', 'ivanov@example.com'),
    ('Петрова Анна Сергеевна', '+79000000002', 'petrova@example.com'),
    ('Сидоров Олег Петрович', '+79000000003', NULL),
    ('Кузнецова Мария Ильинична', '+79000000004', 'kuznetsova@example.com'),
    ('Смирнов Дмитрий Олегович', '+79000000005', NULL),
    ('Волкова Ольга Николаевна', '+79000000006', 'volkova@example.com'),
    ('Морозов Артём Викторович', '+79000000007', NULL),
    ('Соколова Елена Андреевна', '+79000000008', 'sokolova@example.com'),
    ('Попов Максим Денисович', '+79000000009', NULL),
    ('Лебедева Виктория Павловна', '+79000000010', 'lebedeva@example.com'),
    ('Новиков Сергей Александрович','+79000000011', NULL),
    ('Козлова Наталья Игоревна', '+79000000012', 'kozlova@example.com'),
    ('Медведев Павел Романович', '+79000000013', NULL),
    ('Ершова Дарья Владимировна', '+79000000014', 'ershova@example.com'),
    ('Гусев Кирилл Максимович', '+79000000015', NULL),
    ('Титова Алина Сергеевна', '+79000000016', 'titova@example.com'),
    ('Комаров Андрей Ильич', '+79000000017', NULL),
    ('Орлова Полина Дмитриевна', '+79000000018', 'orlova@example.com'),
    ('Захаров Никита Олегович', '+79000000019', NULL),
    ('Белова Софья Артёмовна', '+79000000020', 'belova@example.com');

INSERT INTO device (device_type, brand, model, serial_no, client_id) VALUES
    ('Ноутбук', 'Lenovo', 'IdeaPad 3', 'SN-1001', 1),
    ('Смартфон', 'Samsung', 'Galaxy A54', 'SN-1002', 1),
    ('Ноутбук', 'HP', 'Pavilion 15', 'SN-1003', 2),
    ('Принтер', 'Canon', 'PIXMA G3411', 'SN-1004', 2),
    ('Смартфон', 'Xiaomi', 'Redmi Note 12', 'SN-1005', 3),
    ('Планшет', 'Apple', 'iPad 10', 'SN-1006', 3),
    ('Ноутбук', 'Asus', 'VivoBook 15', 'SN-1007', 4),
    ('Смартфон', 'Apple', 'iPhone 13', 'SN-1008', 4),
    ('Ноутбук', 'Acer', 'Aspire 5', 'SN-1009', 5),
    ('Принтер', 'Epson', 'L3150', 'SN-1010', 5),
    ('Смартфон', 'Honor', 'X8', 'SN-1011', 6),
    ('Ноутбук', 'Dell', 'Inspiron 3520', 'SN-1012', 6),
    ('Смартфон', 'Realme', 'C55', 'SN-1013', 7),
    ('Планшет', 'Samsung', 'Tab A8', 'SN-1014', 7),
    ('Ноутбук', 'MSI', 'Modern 14', 'SN-1015', 8),
    ('Принтер', 'Brother', 'DCP-L2520', 'SN-1016', 8),
    ('Смартфон', 'Google', 'Pixel 7', 'SN-1017', 9),
    ('Ноутбук', 'Huawei', 'MateBook D15', 'SN-1018', 9),
    ('Смартфон', 'Nokia', 'G22', 'SN-1019', 10),
    ('Планшет', 'Lenovo', 'Tab M10', 'SN-1020', 10),
    ('Ноутбук', 'Apple', 'MacBook Air', 'SN-1021', 11),
    ('Смартфон', 'Samsung', 'Galaxy S23', 'SN-1022', 11),
    ('Принтер', 'Xerox', 'Phaser 3020', 'SN-1023', 12),
    ('Ноутбук', 'Lenovo', 'ThinkPad E15', 'SN-1024', 12),
    ('Смартфон', 'Xiaomi', 'Poco X5', 'SN-1025', 13),
    ('Планшет', 'Huawei', 'MatePad 11', 'SN-1026', 13),
    ('Ноутбук', 'HP', 'ProBook 450', 'SN-1027', 14),
    ('Смартфон', 'Apple', 'iPhone 14', 'SN-1028', 14),
    ('Ноутбук', 'Asus', 'Zenbook 14', 'SN-1029', 15),
    ('Смартфон', 'Samsung', 'Galaxy A14', 'SN-1030', 15);

INSERT INTO employee (full_name, position, phone, is_active) VALUES
    ('Алексеев Пётр Сергеевич', 'Мастер', '+79110000001', TRUE),
    ('Михайлова Ирина Олеговна', 'Инженер', '+79110000002', TRUE),
    ('Фёдоров Никита Андреевич', 'Мастер', '+79110000003', TRUE),
    ('Никитина Ольга Павловна', 'Менеджер', '+79110000004', TRUE),
    ('Дмитриев Антон Игоревич', 'Стажёр', '+79110000005', FALSE);

INSERT INTO service (service_name, current_price, is_active) VALUES
    ('Диагностика', 500.00, TRUE),
    ('Замена экрана', 4500.00, TRUE),
    ('Замена АКБ', 1800.00, TRUE),
    ('Чистка', 1200.00, TRUE),
    ('Термопаста', 900.00, TRUE),
    ('Переустановка ОС', 1500.00, TRUE),
    ('Восстановление данных', 3000.00, TRUE),
    ('Клавиатура', 2500.00, TRUE),
    ('Разъём питания', 2200.00, TRUE),
    ('Заправка картриджа', 700.00, TRUE);

INSERT INTO "order" (description, accepted_at, planned_finish_at, finished_at, status_id, employee_id, device_id) VALUES
    ('Не включается', '2024-01-05', '2024-01-10', '2024-01-09', 3, 1, 1),
    ('Разбит экран', '2024-01-07', '2024-01-15', '2024-01-14', 3, 2, 2),
    ('Не печатает', '2024-01-10', '2024-01-20', '2024-01-19', 3, 1, 4),
    ('Шумит', '2024-01-15', NULL, NULL, 2, 3, 3),
    ('Не заряжается', '2024-01-18', '2024-01-25', NULL, 1, 2, 5),
    ('Зависает', '2024-01-20', '2024-01-30', '2024-01-28', 3, 1, 7),
    ('Скол', '2024-01-22', NULL, NULL, 4, 3, 8),
    ('Нет клавиатуры', '2024-02-01', '2024-02-07', '2024-02-06', 3, 2, 9),
    ('Замятие', '2024-02-03', '2024-02-10', '2024-02-09', 3, 1, 10),
    ('Нет сети', '2024-02-05', NULL, NULL, 2, 3, 11),
    ('Перегрев', '2024-02-08', '2024-02-15', '2024-02-14', 3, 2, 12),
    ('Не включается', '2024-02-10', NULL, NULL, 1, 1, 13),
    ('Тачскрин', '2024-02-12', '2024-02-20', '2024-02-19', 3, 4, 14),
    ('Не грузится', '2024-02-15', '2024-02-22', '2024-02-21', 3, 2, 15),
    ('Плохо печатает', '2024-02-18', NULL, NULL, 4, 1, 16),
    ('Выключается', '2024-02-20', '2024-02-28', '2024-02-27', 3, 3, 17),
    ('Wi-Fi', '2024-02-22', NULL, NULL, 2, 2, 18),
    ('Динамик', '2024-03-01', '2024-03-08', '2024-03-07', 3, 1, 19),
    ('Сенсор', '2024-03-03', NULL, NULL, 1, 4, 20),
    ('Шум', '2024-03-05', '2024-03-12', '2024-03-11', 3, 2, 21),
    ('Экран', '2024-03-07', '2024-03-15', '2024-03-14', 3, 3, 22),
    ('Цвет', '2024-03-10', NULL, NULL, 2, 1, 23),
    ('Перегрев', '2024-03-12', '2024-03-20', '2024-03-19', 3, 2, 24),
    ('Заряд', '2024-03-15', '2024-03-22', '2024-03-21', 3, 4, 25),
    ('Не вкл', '2024-03-18', NULL, NULL, 4, 1, 26),
    ('Медленно', '2024-03-20', '2024-03-28', '2024-03-27', 3, 3, 27),
    ('Камера', '2024-03-22', NULL, NULL, 2, 2, 28),
    ('Слетела ОС', '2024-04-01', '2024-04-08', '2024-04-07', 3, 1, 29),
    ('Лоток', '2024-04-03', '2024-04-10', '2024-04-09', 3, 2, 30),
    ('Залитие', '2024-04-05', '2024-04-15', NULL, 2, 3, 1),
    ('Микрофон', '2024-04-07', NULL, NULL, 4, 4, 2),
    ('Корпус', '2024-04-10', '2024-04-18', '2024-04-17', 3, 1, 3),
    ('USB', '2024-04-12', NULL, NULL, 1, 2, 4),
    ('Сенсор', '2024-04-15', '2024-04-22', '2024-04-21', 3, 3, 5),
    ('Печать', '2024-04-17', NULL, NULL, 2, 1, 6),
    ('Шум', '2024-04-20', '2024-04-28', '2024-04-27', 3, 2, 7),
    ('Приложение', '2024-04-22', NULL, NULL, 4, 4, 8),
    ('Разъём', '2024-05-01', '2024-05-08', '2024-05-07', 3, 1, 9),
    ('Тачпад', '2024-05-03', NULL, NULL, 1, 3, 10),
    ('Подсветка', '2024-05-05', '2024-05-12', '2024-05-11', 3, 2, 11),
    ('Обновление', '2024-05-07', NULL, NULL, 2, 1, 12),
    ('Заставка', '2024-05-10', '2024-05-18', '2024-05-17', 3, 3, 13),
    ('Порт', '2024-05-12', NULL, NULL, 4, 4, 14),
    ('HDMI', '2024-05-15', '2024-05-22', '2024-05-21', 3, 1, 15),
    ('Разряд', '2024-05-17', NULL, NULL, 2, 2, 16),
    ('Кнопка', '2024-05-20', '2024-05-28', '2024-05-27', 3, 3, 17),
    ('Bluetooth', '2024-05-22', NULL, NULL, 4, 1, 18),
    ('Вибро', '2024-05-25', '2024-06-01', '2024-05-31', 3, 4, 19),
    ('Падение', '2024-05-27', '2024-06-05', NULL, 2, 2, 20),
    ('Сканер', '2024-05-30', '2024-06-07', '2024-06-06', 3, 1, 21);

INSERT INTO order_item (quantity, unit_price, service_id, order_id)
SELECT 1, s.current_price, s.service_id, o.order_id
FROM "order" o JOIN service s ON s.service_id = 1;

INSERT INTO order_item (quantity, unit_price, service_id, order_id)
SELECT 1, s.current_price, s.service_id, o.order_id
FROM "order" o JOIN service s ON s.service_id = 2
WHERE o.order_id % 2 = 0;

INSERT INTO order_item (quantity, unit_price, service_id, order_id)
SELECT 1, s.current_price, s.service_id, o.order_id
FROM "order" o JOIN service s ON s.service_id = 3
WHERE o.order_id % 3 = 0;

INSERT INTO order_item (quantity, unit_price, service_id, order_id)
SELECT 1, s.current_price, s.service_id, o.order_id
FROM "order" o JOIN service s ON s.service_id = 4
WHERE o.order_id % 5 = 0;


-- Нагрузочный набор (10 000 заказов)


INSERT INTO "order" (description, accepted_at, planned_finish_at, finished_at, status_id, employee_id, device_id)
SELECT
    'Заказ #' || gs,
    DATE '2023-01-01' + (gs % 700),
    CASE WHEN gs % 3 = 0 THEN DATE '2023-01-10' + (gs % 700) ELSE NULL END,
    CASE WHEN gs % 4 = 0 THEN DATE '2023-01-15' + (gs % 700) ELSE NULL END,
    CASE WHEN gs % 4 = 0 THEN 3
         WHEN gs % 7 = 0 THEN 4
         WHEN gs % 5 = 0 THEN 2
         ELSE 1 END,
    (gs % 4) + 1,
    (gs % 30) + 1
FROM generate_series(1, 10000) gs;

INSERT INTO order_item (quantity, unit_price, service_id, order_id)
SELECT 1, s.current_price, s.service_id, o.order_id
FROM "order" o JOIN service s ON s.service_id = ((o.order_id % 10) + 1)
WHERE o.order_id > 100;

 

CREATE INDEX idx_order_device_id          ON "order"(device_id);
CREATE INDEX idx_order_accepted_at        ON "order"(accepted_at);
CREATE INDEX idx_order_status_accepted_at ON "order"(status_id, accepted_at);
CREATE INDEX idx_order_item_order_id      ON order_item(order_id);
CREATE INDEX idx_order_item_service_id    ON order_item(service_id);

ANALYZE;


DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'sc_readonly') THEN
        CREATE ROLE sc_readonly LOGIN PASSWORD 'changeme_readonly';
    END IF;
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'sc_app') THEN
        CREATE ROLE sc_app LOGIN PASSWORD 'changeme_app';
    END IF;
END $$;

REVOKE ALL ON SCHEMA service_center FROM PUBLIC;
REVOKE ALL ON ALL TABLES    IN SCHEMA service_center FROM sc_readonly, sc_app;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA service_center FROM sc_readonly, sc_app;
REVOKE ALL ON SCHEMA service_center FROM sc_readonly, sc_app;

GRANT USAGE ON SCHEMA service_center TO sc_readonly, sc_app;

GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO sc_readonly;

GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO sc_app;
GRANT INSERT, UPDATE ON service_center."order"    TO sc_app;
GRANT INSERT, UPDATE ON service_center.order_item TO sc_app;

GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA service_center TO sc_app;