SET search_path TO service_center, public;

-- I01: FK-поле device_id в order
CREATE INDEX idx_order_device_id ON "order"(device_id);

-- I02: селективный поиск по дате приёма (Q01, Q08, Q10)
CREATE INDEX idx_order_accepted_at ON "order"(accepted_at);

-- I03: составной (status_id, accepted_at) под Q01, Q08
CREATE INDEX idx_order_status_accepted_at ON "order"(status_id, accepted_at);

-- Дополнительные FK-индексы для JOIN order_item
CREATE INDEX idx_order_item_order_id   ON order_item(order_id);
CREATE INDEX idx_order_item_service_id ON order_item(service_id);

ANALYZE;