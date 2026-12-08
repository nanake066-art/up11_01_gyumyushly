SET search_path TO service_center, public;


SELECT order_id, accepted_at, planned_finish_at, status_id, employee_id, device_id
FROM "order"
WHERE status_id IN (1, 2)
  AND accepted_at BETWEEN DATE '2024-04-01' AND DATE '2024-05-31'
ORDER BY accepted_at;


SELECT client_id, full_name, phone
FROM client
WHERE full_name ILIKE '%иван%';

SELECT device_id, brand, model, serial_no
FROM device
WHERE brand ILIKE '%samsung%' OR model ILIKE '%samsung%';


SELECT o.order_id, o.accepted_at, o.status_id,
       c.full_name   AS client_name,
       d.brand || ' ' || d.model AS device,
       e.full_name   AS employee_name
FROM "order" o
JOIN device   d ON d.device_id   = o.device_id
JOIN client   c ON c.client_id   = d.client_id
JOIN employee e ON e.employee_id = o.employee_id
ORDER BY o.order_id;


SELECT c.client_id, c.full_name, COUNT(o.order_id) AS orders_count
FROM client c
LEFT JOIN device d      ON d.client_id = c.client_id
LEFT JOIN "order" o     ON o.device_id = d.device_id
GROUP BY c.client_id, c.full_name
ORDER BY orders_count DESC, c.client_id;


SELECT o.order_id, SUM(oi.quantity * oi.unit_price) AS total
FROM "order" o
JOIN order_item oi ON oi.order_id = o.order_id
GROUP BY o.order_id
ORDER BY o.order_id;


SELECT e.employee_id, e.full_name, COUNT(*) AS completed_orders
FROM employee e
JOIN "order" o ON o.employee_id = e.employee_id
WHERE o.status_id = 3
GROUP BY e.employee_id, e.full_name
HAVING COUNT(*) >= 3
ORDER BY completed_orders DESC;


WITH order_totals AS (
    SELECT order_id, SUM(quantity * unit_price) AS total
    FROM order_item
    GROUP BY order_id
), avg_total AS (
    SELECT AVG(total) AS avg_cost FROM order_totals
)
SELECT ot.order_id, ot.total
FROM order_totals ot, avg_total a
WHERE ot.total > a.avg_cost
ORDER BY ot.total DESC;


SELECT order_id, accepted_at, planned_finish_at, status_id
FROM "order"
WHERE status_id IN (1, 2)
  AND planned_finish_at IS NOT NULL
  AND planned_finish_at < CURRENT_DATE
ORDER BY planned_finish_at;


SELECT s.service_name, SUM(oi.quantity) AS total_qty
FROM order_item oi
JOIN service s ON s.service_id = oi.service_id
GROUP BY s.service_id, s.service_name
ORDER BY total_qty DESC
LIMIT 5;


SELECT
    COUNT(*) FILTER (WHERE status_id = 1) AS accepted_cnt,
    COUNT(*) FILTER (WHERE status_id = 2) AS in_progress_cnt,
    COUNT(*) FILTER (WHERE status_id = 3) AS completed_cnt,
    COUNT(*) FILTER (WHERE status_id = 4) AS cancelled_cnt,
    COALESCE(SUM(
        CASE WHEN status_id = 3
             THEN (SELECT SUM(quantity * unit_price) FROM order_item oi WHERE oi.order_id = o.order_id)
             ELSE 0
        END
    ), 0) AS completed_total
FROM "order" o
WHERE accepted_at >= DATE '2024-04-01'
  AND accepted_at <  DATE '2024-05-01';