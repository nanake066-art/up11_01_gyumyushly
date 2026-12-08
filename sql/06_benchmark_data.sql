SET search_path TO service_center, public;


INSERT INTO "order" (description, accepted_at, planned_finish_at, finished_at, status_id, employee_id, device_id)
SELECT
    'Нагрузочный заказ #' || gs,
    DATE '2023-01-01' + (gs % 700),
    CASE WHEN gs % 3 = 0 THEN DATE '2023-01-10' + (gs % 700) ELSE NULL END,
    CASE WHEN gs % 4 = 0 THEN DATE '2023-01-15' + (gs % 700) ELSE NULL END,
    CASE
        WHEN gs % 4 = 0 THEN 3  
        WHEN gs % 7 = 0 THEN 4   
        WHEN gs % 5 = 0 THEN 2   
        ELSE 1                   
    END,
    (gs % 4) + 1,              
    (gs % 30) + 1               
FROM generate_series(1, 10000) gs
WHERE NOT (CASE
        WHEN gs % 4 = 0 THEN 3
        WHEN gs % 7 = 0 THEN 4
        WHEN gs % 5 = 0 THEN 2
        ELSE 1
    END = 3 AND (gs % 4 <> 0)) 
;


INSERT INTO order_item (quantity, unit_price, service_id, order_id)
SELECT 1, s.current_price, s.service_id, o.order_id
FROM "order" o
JOIN service s ON s.service_id = ((o.order_id % 10) + 1)
WHERE o.order_id > 100
ON CONFLICT (order_id, service_id) DO NOTHING;

ANALYZE;