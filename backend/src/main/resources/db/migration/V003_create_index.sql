-- V003__create_index.sql
-- Скрипт для создания индексов

CREATE INDEX idx_orders_date_created ON orders (date_created);
CREATE INDEX idx_order_product_order_id ON order_product (order_id);
CREATE INDEX idx_order_product_product_id ON order_product (product_id);
