SET search_path TO service_center, public;


DROP TABLE IF EXISTS service_center.order_item CASCADE;
DROP TABLE IF EXISTS service_center."order"    CASCADE;
DROP TABLE IF EXISTS service_center.service    CASCADE;
DROP TABLE IF EXISTS service_center.status     CASCADE;
DROP TABLE IF EXISTS service_center.employee   CASCADE;
DROP TABLE IF EXISTS service_center.device     CASCADE;
DROP TABLE IF EXISTS service_center.client     CASCADE;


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
    CONSTRAINT fk_device_client
        FOREIGN KEY (client_id) REFERENCES client(client_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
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

    CONSTRAINT fk_order_status
        FOREIGN KEY (status_id) REFERENCES status(status_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_order_employee
        FOREIGN KEY (employee_id) REFERENCES employee(employee_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_order_device
        FOREIGN KEY (device_id) REFERENCES device(device_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT chk_order_planned_after_accepted
        CHECK (planned_finish_at IS NULL OR planned_finish_at >= accepted_at),
    CONSTRAINT chk_order_completed_has_finish
        CHECK (
            (status_id = 3 AND finished_at IS NOT NULL)
            OR
            (status_id <> 3 AND finished_at IS NULL)
        ),
    CONSTRAINT chk_order_finished_after_accepted
        CHECK (finished_at IS NULL OR finished_at >= accepted_at)
);


CREATE TABLE order_item (
    order_item_id  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    quantity       INT           NOT NULL,
    unit_price     NUMERIC(10,2) NOT NULL,
    service_id     INT           NOT NULL,
    order_id       INT           NOT NULL,

    CONSTRAINT fk_order_item_service
        FOREIGN KEY (service_id) REFERENCES service(service_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_order_item_order
        FOREIGN KEY (order_id) REFERENCES "order"(order_id)
        ON DELETE CASCADE ON UPDATE CASCADE,

    CONSTRAINT chk_order_item_quantity_positive CHECK (quantity > 0),
    CONSTRAINT chk_order_item_price_non_negative CHECK (unit_price >= 0),

    CONSTRAINT uq_order_item_order_service UNIQUE (order_id, service_id)
);