CREATE DATABASE service_center
    WITH ENCODING 'UTF8'
         LC_COLLATE 'C'
         LC_CTYPE   'C'
         TEMPLATE   template0;

\connect service_center

CREATE SCHEMA IF NOT EXISTS service_center;
COMMENT ON SCHEMA service_center IS 'Пользовательская схема сервисного центра';