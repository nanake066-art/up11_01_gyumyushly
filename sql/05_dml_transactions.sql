-- 05_dml_transactions.sql
-- Работает в Supabase SQL Editor и в psql (без \gset)
SET search_path TO service_center, public;

-- D01: создать тестовый заказ и позиции одной транзакцией (COMMIT)
BEGIN;

WITH new_order AS (
    INSERT INTO "order" (description, accepted_at, status_id, employee_id, device_id)
    VALUES ('Тестовый заказ D01', CURRENT_DATE, 1, 1, 1)
    RETURNING order_id
)
INSERT INTO order_item (quantity, unit_price, service_id, order_id)
SELECT 1,  500.00, 1, order_id FROM new_order
UNION ALL
SELECT 2, 1800.00, 3, order_id FROM new_order;

COMMIT;

-- D02: перевести заказ в статус «Завершён» и проставить finished_at
BEGIN;
UPDATE "order"
SET status_id = 3, finished_at = CURRENT_DATE
WHERE description = 'Тестовый заказ D01';
COMMIT;

-- D03: удалить тестовый заказ (CASCADE удалит позиции)
BEGIN;
DELETE FROM "order" WHERE description = 'Тестовый заказ D01';
COMMIT;

-- D04: UPDATE + ROLLBACK — цена услуги не должна измениться
BEGIN;
UPDATE service SET current_price = current_price + 1000 WHERE service_id = 1;
ROLLBACK;

-- Проверка: цена та же, что была
SELECT service_id, current_price FROM service WHERE service_id = 1;