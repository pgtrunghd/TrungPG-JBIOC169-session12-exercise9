-- Bước 3: Session B thêm đơn hàng mới thỏa mãn điều kiện và COMMIT ngay
BEGIN;
INSERT INTO orders (customer_id, product_id, quantity, total_amount) VALUES (1, 1, 8, 800.00);
COMMIT;

-- Bước 3: Session B lại thêm đơn hàng mới có quantity > 5 và COMMIT
BEGIN;
INSERT INTO orders (customer_id, product_id, quantity, total_amount) VALUES (1, 1, 10, 1000.00);
COMMIT;