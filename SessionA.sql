-- =============================================================================
-- BÀI THỰC HÀNH: TRANSACTION - HIỆN TƯỢNG PHANTOM READ
-- Học viên: [Họ và tên của bạn]
-- =============================================================================

-- -----------------------------------------------------------------------------
-- YÊU CẦU 1: Tạo các bảng dữ liệu nếu chưa có (Chạy trước tiên)
-- -----------------------------------------------------------------------------

-- 1. Tạo bảng khách hàng (customers)
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    email VARCHAR(50)
);

-- 2. Tạo bảng sản phẩm (products)
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    price NUMERIC(10,2) NOT NULL,
    stock INT NOT NULL
);

-- 3. Tạo bảng đơn hàng (orders)
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    product_id INT REFERENCES products(product_id),
    quantity INT NOT NULL,
    total_amount NUMERIC(12,2),
    order_date TIMESTAMP DEFAULT NOW()
);

-- Thêm dữ liệu mẫu bắt buộc để test điều kiện (quantity > 5)
INSERT INTO customers (name, email) VALUES ('Nguyen Van A', 'a@gmail.com');
INSERT INTO products (name, price, stock) VALUES ('Sản phẩm X', 100.00, 50);
-- Chèn sẵn 1 đơn hàng có quantity = 6 (thỏa mãn điều kiện > 5)
INSERT INTO orders (customer_id, product_id, quantity, total_amount) VALUES (1, 1, 6, 600.00);


-- =============================================================================
-- YÊU CẦU 2: Thử nghiệm với Isolation Level "READ COMMITTED"
-- (Mục tiêu: Quan sát lỗi Phantom Read xảy ra khi đếm số lượng)
-- =============================================================================

--- [SESSION A] ---
-- Bước 1: Thiết lập mức độ cô lập và bắt đầu Transaction
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
BEGIN;

-- Bước 2: Đếm số lượng đơn hàng có số lượng > 5 lần thứ 1
SELECT COUNT(*) FROM orders WHERE quantity > 5;
-- KẾT QUẢ QUAN SÁT: Đếm được giá trị là 1.

--- [SESSION B] (Chạy đồng thời ở cửa sổ/tab khác tại thời điểm này) ---
-- Bước 3: Session B thêm đơn hàng mới thỏa mãn điều kiện và COMMIT ngay

--- [SESSION A] ---
-- Bước 4: Session A thực hiện đếm lại lần thứ 2 (trong cùng một transaction)
SELECT COUNT(*) FROM orders WHERE quantity > 5;
-- KẾT QUẢ QUAN SÁT: Đếm được giá trị là 2.
-- => Giải thích: Hiện tượng Phantom Read XẢY RA vì bỗng dưng xuất hiện thêm 1 "bóng ma" dữ liệu mới từ Session B.

-- Bước 5: Kết thúc Transaction của Session A
COMMIT;


-- =============================================================================
-- YÊU CẦU 3: Thử nghiệm với Isolation Level "REPEATABLE READ" (Hoặc SERIALIZABLE)
-- (Mục tiêu: Khắc phục hiện tượng Phantom Read)
-- =============================================================================
-- Làm sạch dữ liệu của lần test trước (Xóa đơn hàng thứ 2 vừa thêm)
DELETE FROM orders WHERE quantity = 8;

--- [SESSION A] ---
-- Bước 1: Thiết lập mức độ cô lập REPEATABLE READ và bắt đầu Transaction
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
BEGIN;

-- Bước 2: Đếm số lượng đơn hàng lần thứ 1
SELECT COUNT(*) FROM orders WHERE quantity > 5;
-- KẾT QUẢ QUAN SÁT: Đếm được giá trị là 1.

--- [SESSION B] (Chạy đồng thời ở cửa sổ/tab khác tại thời điểm này) ---
-- Bước 3: Session B lại thêm đơn hàng mới có quantity > 5 và COMMIT

--- [SESSION A] ---
-- Bước 4: Session A thực hiện đếm lại lần thứ 2
SELECT COUNT(*) FROM orders WHERE quantity > 5;
-- KẾT QUẢ QUAN SÁT: Đếm được giá trị VẪN LÀ 1.
-- => Giải thích: Hiện tượng Phantom Read ĐÃ ĐƯỢC KHẮC PHỤC (Dữ liệu nhất quán từ đầu đến cuối transaction).

-- Bước 5: Kết thúc Transaction của Session A
COMMIT;