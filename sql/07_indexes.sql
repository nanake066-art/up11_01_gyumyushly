SET search_path TO service_center, public;

CREATE INDEX idx_order_device_id ON "order"(device_id);

CREATE INDEX idx_order_accepted_at ON "order"(accepted_at);

CREATE INDEX idx_order_status_accepted_at ON "order"(status_id, accepted_at);

CREATE INDEX idx_order_item_order_id   ON order_item(order_id);
CREATE INDEX idx_order_item_service_id ON order_item(service_id);

ANALYZ