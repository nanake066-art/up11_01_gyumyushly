SET search_path TO service_center, public;

DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'sc_readonly') THEN
        CREATE ROLE sc_readonly LOGIN PASSWORD 'changeme_readonly';
    END IF;
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'sc_app') THEN
        CREATE ROLE sc_app LOGIN PASSWORD 'changeme_app';
    END IF;
END $$;

-- Снять старые права с обеих ролей, чтобы начать с чистого листа
REVOKE ALL ON SCHEMA service_center FROM PUBLIC;
REVOKE ALL ON ALL TABLES    IN SCHEMA service_center FROM sc_readonly, sc_app;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA service_center FROM sc_readonly, sc_app;
REVOKE ALL ON SCHEMA service_center FROM sc_readonly, sc_app;

-- Доступ к схеме
GRANT USAGE ON SCHEMA service_center TO sc_readonly, sc_app;

-- Наблюдатель: только чтение
GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO sc_readonly;

-- Оператор: чтение рабочих таблиц
GRANT SELECT ON service_center."order"     TO sc_app;
GRANT SELECT ON service_center.order_item  TO sc_app;
GRANT SELECT ON service_center.client      TO sc_app;
GRANT SELECT ON service_center.device      TO sc_app;
GRANT SELECT ON service_center.employee    TO sc_app;
GRANT SELECT ON service_center.service     TO sc_app;
GRANT SELECT ON service_center.status      TO sc_app;

-- Оператор: изменение только заказов и позиций
GRANT INSERT, UPDATE ON service_center."order"    TO sc_app;
GRANT INSERT, UPDATE ON service_center.order_item TO sc_app;

-- Последовательности для INSERT (IDENTITY)
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA service_center TO sc_app;
