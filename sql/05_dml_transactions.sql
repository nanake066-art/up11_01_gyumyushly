SET search_path TO service_center, public;


BEGIN;
INSERT INTO "order" (description, accepted_at, status_id, employee_id, device_id)
VALUES ('Тестовый заказ D01', CURRENT_DATE, 1, 1, 1)
RETURNING order_id \gset

INSERT INTO order_item (quantity, unit_price, service_id, order_id)
VALUES (1, 500.00, 1, :order_id), (2, 1800.00, 3, :order_id);
COMMIT;


BEGIN;
UPDATE "order"
SET status_id = 3, finished_at = CURRENT_DATE
WHERE order_id = :order_id;
COMMIT;


BEGIN;
DELETE FROM "order" WHERE order_id = :order_id;  
COMMIT;


BEGIN;
UPDATE service SET current_price = current_price + 1000 WHERE service_id = 1;
ROLLBACK;
SELECT service_id, current_price FROM service WHERE service_id = 1;