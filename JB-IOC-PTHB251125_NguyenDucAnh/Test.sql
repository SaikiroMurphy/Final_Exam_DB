-- Tạo bảng customer
CREATE TABLE IF NOT EXISTS customer(
    customer_id VARCHAR(5) PRIMARY KEY NOT NULL,
    customer_full_name VARCHAR(100) NOT NULL,
    customer_email VARCHAR(100) NOT NULL UNIQUE,
    customer_phone VARCHAR(15) NOT NULL,
    customer_address VARCHAR(255) NOT NULL
);

-- Tạo bảng room
CREATE TABLE IF NOT EXISTS room(
    room_id VARCHAR(5) PRIMARY KEY NOT NULL,
    room_type VARCHAR(50) NOT NULL,
    room_price DECIMAL(10,2) NOT NULL,
    room_status VARCHAR(20) NOT NULL,
    room_area INT NOT NULL
);

-- Tạo bảng booking
CREATE TABLE IF NOT EXISTS booking (
    booking_id SERIAL PRIMARY KEY NOT NULL,
    customer_id VARCHAR(5) REFERENCES customer(customer_id) NOT NULL,
    room_id VARCHAR(5) REFERENCES room(room_id) NOT NULL,
    check_in_date DATE NOT NULL,
    check_out_date DATE NOT NULL,
    total_amount DECIMAL(10,2)
);

-- Tạo bảng payment
CREATE TABLE IF NOT EXISTS payment(
    payment_id SERIAL PRIMARY KEY NOT NULL,
    booking_id INT REFERENCES booking(booking_id) NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    payment_date DATE NOT NULL,
    payment_amount DECIMAL(10,2) NOT NULL
);

-- Chèn dữ liệu vào bảng customer
INSERT INTO customer VALUES 
('C001', 'Nguyen Anh Tu', 'tu.nguyen @example.com', '0912345678', 'Hanoi, Vietnam'),
('C002', 'Tran Thi Mai', 'mai.tran @example.com', '0923456789', 'Ho Chi Minh, Vietnam'),
('C003', 'Le Minh Hoang', 'hoang.le @example.com', '0934567890', 'Danang, Vietnam'),
('C004', 'Pham Hoang Nam', 'nam.pham @example.com', '0945678901', 'Hue, Vietnam'),
('C005', 'Vu Minh Thu', 'thu.vu @example.com', '0956789012', 'Hai Phong, Vietnam')

-- Chèn dữ liệu vào bảng room
INSERT INTO room VALUES
('R001', 'Single', 100.0, 'Available', 25),
('R002', 'Double', 150.0, 'Booked', 40),
('R003', 'Suite', 250.0, 'Available', 60),
('R004', 'Single', 120.0, 'Booked', 30),
('R005', 'Double', 160.0, 'Available', 35)

-- Chèn dữ liệu vào bảng booking
INSERT INTO booking VALUES
(1, 'C001', 'R001', '2025-03-01', '2025-03-05', 400.0),
(2, 'C002', 'R002', '2025-03-02', '2025-03-06', 600.0),
(3, 'C003', 'R003', '2025-03-03', '2025-03-07', 1000.0),
(4, 'C004', 'R004', '2025-03-04', '2025-03-08', 480.0),
(5, 'C005', 'R005', '2025-03-05', '2025-03-09', 800.0)

-- Chèn dữ liệu vào bảng payment
INSERT INTO payment VALUES
(1, 1, 'Cash', '2025-03-05', 400.0),
(2, 2, 'Credit Card', '2025-03-06', 600.0),
(3, 3, 'Bank Transfer', '2025-03-07', 1000.0),
(4, 4, 'Cash', '2025-03-08', 480.0),
(5, 5, 'Credit Card', '2025-03-09', 800.0)

-- Cập nhật dữ liệu
UPDATE booking  SET total_amount = total_amount * 0.9 WHERE check_in_date < '2025-03-03';

-- Xóa dữ liệu
DELETE FROM payment WHERE payment_method LIKE 'Cash' AND payment_amount < 500;

-- Lấy thông tin khách hàng gồm: mã khách hàng, họ tên, email, số điện thoại được sắp xếp theo họ tên khách hàng giảm dần.
SELECT customer_id, customer_full_name, customer_email, customer_phone
FROM customer
ORDER BY customer_full_name DESC;

-- Lấy thông tin các phòng khách sạn gồm: mã phòng, loại phòng, giá phòng và diện tích phòng, sắp xếp theo diện tích phòng tăng dần.
SELECT room_id, room_type, room_price, room_area
FROM room
ORDER BY room_area ASC;

-- Lấy thông tin khách hàng và phòng khách sạn đã đặt gồm: họ tên khách hàng, mã phòng, ngày nhận phòng và ngày trả phòng.
SELECT cus.customer_full_name, b.room_id, b.check_in_date, b.check_out_date
FROM booking b 
JOIN customer cus
ON b.customer_id = cus.customer_id;

-- Lấy danh sách khách hàng và tổng tiền đã thanh toán khi đặt phòng, gồm mã khách hàng, họ tên khách hàng, phương thức thanh toán và số tiền thanh toán, sắp xếp theo số tiền thanh toán tăng dần.
SELECT cus.customer_id, cus.customer_full_name, pm.payment_method, pm.payment_amount
FROM payment pm
FULL JOIN booking b
ON pm.booking_id = b.booking_id
FULL JOIN customer cus
ON b.customer_id = cus.customer_id
ORDER BY pm.payment_amount ASC;

-- Lấy tất cả thông tin khách hàng từ vị trí thứ 2 đến thứ 4 trong bảng Customer được sắp xếp theo tên khách hàng (Z-A)
SELECT * FROM customer
ORDER BY customer_full_name DESC
LIMIT 3 OFFSET 1;

-- Lấy danh sách khách hàng đã đặt ít nhất 2 phòng gồm : mã khách hàng, họ tên khách hàng và số lượng phòng đã đặt.
SELECT cus.customer_id, cus.customer_full_name,
COUNT(DISTINCT b.room_id)
FROM booking b
JOIN customer cus
ON b.customer_id = cus.customer_id
GROUP BY cus.customer_id, cus.customer_full_name
HAVING COUNT(DISTINCT b.room_id) >= 2;

-- Lấy danh sách các phòng từng có ít nhất 3 khách hàng đặt, gồm mã phòng, loại phòng, giá phòng và số lần đã đặt.
SELECT r.room_id,
    r.room_type,
    r.room_price,
    COUNT(DISTINCT b.customer_id)
FROM booking b
    JOIN room r ON b.room_id = r.room_id
GROUP BY r.room_id
HAVING COUNT(DISTINCT b.customer_id) >= 3;

-- Lấy danh sách các khách hàng có tổng số tiền đã thanh toán lớn hơn 1000, gồm mã khách hàng, họ tên khách hàng, mã phòng, tổng số tiền đã thanh toán.
SELECT cus.customer_id, cus.customer_full_name, b.room_id, SUM(pm.payment_amount)
FROM customer cus
JOIN booking b
ON b.customer_id = cus.customer_id
JOIN payment pm
ON pm.booking_id = b.booking_id
GROUP BY cus.customer_id, b.room_id
HAVING SUM(pm.payment_amount) > 1000;

-- Lấy danh sách các khách hàng gồm : mã KH, Họ tên, email, sđt có họ tên chứa chữ "Minh" hoặc địa chỉ ở "Hanoi". Sắp xếp kết quả theo họ tên tăng dần.
SELECT cus.customer_id, cus.customer_full_name, cus.customer_email, cus.customer_phone
FROM customer cus
WHERE cus.customer_full_name ILIKE '%Minh%' OR cus.customer_address ILIKE '%Hanoi%'
ORDER BY cus.customer_full_name ASC;

-- Lấy danh sách thông tin các phòng gồm : mã phòng, loại phòng, giá , sắp xếp theo giá phòng giảm dần.Chỉ lấy 5 phòng và bỏ qua 5 phòng đầu tiên (tức là lấy kết quả của trang thứ 2, biết mỗi trang có 5 phòng).
SELECT room_id, room_type, room_price
FROM room
ORDER BY room_price DESC
LIMIT 5 OFFSET 5;

-- Hãy tạo một view để lấy thông tin các phòng và khách hàng đã đặt, với điều kiện ngày nhận phòng nhỏ hơn ngày 2025-03-04. Cần hiển thị các thông tin sau: Mã phòng, Loại phòng, Mã khách hàng, họ tên khách hàng
CREATE VIEW booked_cus_and_room 
AS
SELECT b.room_id, r.room_type, b.customer_id, cus.customer_full_name
FROM booking b
JOIN room r
ON b.room_id = r.room_id
JOIN customer cus
ON b.customer_id = cus.customer_id
WHERE b.check_in_date < '2025-03-04';

-- Hãy tạo một view để lấy thông tin khách hàng và phòng đã đặt, với điều kiện diện tích phòng lớn hơn 30 m². Cần hiển thị các thông tin sau: Mã khách hàng, Họ tên khách hàng, Mã phòng, Diện tích phòng, Ngày nhận phòng
CREATE VIEW booked_cus_and_room_1 AS
SELECT b.customer_id,
    cus.customer_full_name,
    b.room_id,
    r.room_area,
    b.check_in_date
FROM booking b
    JOIN room r ON b.room_id = r.room_id
    JOIN customer cus ON b.customer_id = cus.customer_id
WHERE r.room_area > 30;

-- Hãy tạo một trigger check_insert_booking để kiểm tra dữ liệu mối khi chèn vào bảng Booking.Kiểm tra nếu ngày đặt phòng mà sau ngày trả phòng thì thông báo lỗi với nội dung “ Ngày đặt phòng không thể sau ngày trả phòng được ! ” và hủy thao tác chèn dữ liệu vào bảng.
CREATE FUNCTION func_check_insert_booking() 
RETURNS TRIGGER AS $$
    BEGIN
        IF NEW.check_out_date < NEW.check_in_date then RAISE EXCEPTION 'Ngày đặt phòng không thể sau ngày trả phòng được!';
        END IF;
        RETURN new;
    END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER check_insert_booking
BEFORE INSERT ON booking
FOR EACH ROW
EXECUTE FUNCTION func_check_insert_booking();



-- Viết store procedure có tên add_customer để thêm mới một khách hàng với đầy đủ các thông tin cần thiết.
CREATE PROCEDURE add_customer(customer_id_in VARCHAR(5), customer_full_name_in VARCHAR(100), customer_email_in VARCHAR(100), customer_phone_in VARCHAR(15), customer_address_in VARCHAR(255)) LANGUAGE plpgsql AS
$$
BEGIN
    INSERT INTO customer VALUES (customer_id_in, customer_full_name_in, customer_email_in, customer_phone_in, customer_address_in);
END;
$$;

-- Hãy tạo một Stored Procedure có tên là add_payment để thực hiện việc thêm một thanh to án mới cho một lần đặt phòng.
-- CREATE PROCEDURE add_payment(
--     p_booking_id INT,
--     p_payment_method VARCHAR(50),
--     p_payment_amount DECIMAL(10,2),
--     p_payment_date DATE

-- ) LANGUAGE plpgsql AS $$ BEGIN
-- INSERT INTO customer
-- VALUES (
--         customer_id_in,
--         customer_full_name_in,
--         customer_email_in,
--         customer_phone_in,
--         customer_address_in
--     );
-- END;
-- $$;