CREATE DATABASE HN_KS24_CNTT1_TranHuuNhat_05;
USE HN_KS24_CNTT1_TranHuuNhat_05;

-- xóa bảng  
DROP TABLE IF EXISTS Payment;
DROP TABLE IF EXISTS LiveSession;
DROP TABLE IF EXISTS Studio;
DROP TABLE IF EXISTS Creator;

-- tạo bảng creator 
CREATE TABLE Creator (
    creator_id VARCHAR(5) PRIMARY KEY NOT NULL,
    creator_name VARCHAR(100) NOT NULL,
    creator_email VARCHAR(100) NOT NULL UNIQUE,
    creator_phone VARCHAR(15) NOT NULL UNIQUE,
    creator_platform VARCHAR(50) NOT NULL 
);

-- tạo bảng studio 
CREATE TABLE Studio (
    studio_id VARCHAR(5) PRIMARY KEY NOT NULL,
    studio_name VARCHAR(100) NOT NULL,
    studio_location VARCHAR(100) NOT NULL,
    hourly_price DECIMAL(10,2) NOT NULL,
    studio_status VARCHAR(20) NOT NULL
);

-- tạo bảng livesession 
CREATE TABLE LiveSession (
    session_id INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    creator_id VARCHAR(5) NOT NULL,
    studio_id VARCHAR(5) NOT NULL,
    session_date DATE NOT NULL,
    duration_hours INT NOT NULL,
    FOREIGN KEY (creator_id) REFERENCES Creator(creator_id),
    FOREIGN KEY (studio_id) REFERENCES Studio(studio_id)
);

-- tạo bảng payment 
CREATE TABLE Payment (
    payment_id INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    session_id INT NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    payment_amount DECIMAL(10,2) NOT NULL,
    payment_date DATE NOT NULL,
    FOREIGN KEY (session_id) REFERENCES LiveSession(session_id)
);

-- insert dữ liệu 
INSERT INTO Creator (creator_id, creator_name, creator_email, creator_phone, creator_platform) VALUES 
('CR01', 'Nguyen Van A', 'a@live.com', '0901111111', 'Tiktok'),
('CR02', 'Tran Thi B', 'b@live.com', '0902222222', 'Youtube'),
('CR03', 'Le Minh C', 'c@live.com', '0903333333', 'Facebook'),
('CR04', 'Pham Thi D', 'd@live.com', '0904444444', 'Tiktok'),
('CR05', 'Vu Hoang E', 'e@live.com', '0905555555', 'Shopee live');

INSERT INTO Studio (studio_id, studio_name, studio_location, hourly_price, studio_status) VALUES 
('ST01', 'Studio A', 'Ha Noi', 20.00, 'Available'),
('ST02', 'Studio B', 'HCM', 25.00, 'Available'),
('ST03', 'Studio C', 'Danang', 30.00, 'Booked'),
('ST04', 'Studio D', 'Ha Noi', 22.00, 'Available'),
('ST05', 'Studio E', 'Can Tho', 18.00, 'Maintenance');

INSERT INTO LiveSession (creator_id, studio_id, session_date, duration_hours) VALUES 
('CR01', 'ST01', '2025-05-01', 3),
('CR02', 'ST02', '2025-05-02', 4),
('CR03', 'ST03', '2025-05-03', 2),
('CR01', 'ST04', '2025-05-04', 5),
('CR05', 'ST02', '2025-05-05', 1);

INSERT INTO Payment (session_id, payment_method, payment_amount, payment_date) VALUES 
(1, 'Cash', 60.00, '2025-05-01'),
(2, 'Credit Card', 100.00, '2025-05-02'),
(3, 'Bank Transfer', 60.00, '2025-05-03'),
(4, 'Credit Card', 110.00, '2025-05-04'),
(5, 'Cash', 25.00, '2025-05-05');

-- Cập nhật creator_platform của creator CR03 thành "YouTube" 
UPDATE Creator SET creator_platform = 'Youtube' WHERE creator_id = 'CR03';

-- Do studio ST05 hoạt động trở lại, cập nhật studio_status = 'Available' và giảm hourly_price 10%
UPDATE Studio 
SET studio_status = 'Available', 
    hourly_price = hourly_price * 0.9 
WHERE studio_id = 'ST05';

-- Xóa các payment có payment_method = 'Cash' và payment_date trước ngày 2025-05-03
DELETE FROM Payment 
WHERE payment_method = 'Cash' AND payment_date < '2025-05-03';

-- Liệt kê studio có studio_status = 'Available' và hourly_price > 20 
SELECT * FROM Studio 
WHERE studio_status = 'Available' AND hourly_price > 20;

-- Lấy thông tin creator (creator_name, creator_phone) có nền tảng là TikTok 
SELECT creator_name, creator_phone FROM Creator 
WHERE creator_platform = 'Tiktok';

-- Hiển thị danh sách studio gồm studio_id, studio_name, hourly_price sắp xếp theo giá thuê giảm dần
SELECT studio_id, studio_name, hourly_price FROM Studio 
ORDER BY hourly_price DESC;

-- Lấy 3 payment đầu tiên có payment_method = 'Credit Card' 
SELECT * FROM Payment 
WHERE payment_method = 'Credit Card' 
LIMIT 3;

-- Hiển thị danh sách creator gồm creator_id, creator_name bỏ qua 2 bản ghi đầu và lấy 2 bản ghi tiếp theo 
SELECT creator_id, creator_name FROM Creator 
LIMIT 2 OFFSET 2;

-- Hiển thị danh sách livestream gồm: session_id, creator_name, studio_name, duration_hours, payment_amount
SELECT 
l.session_id, c.creator_name, s.studio_name, l.duration_hours, p.payment_amount
FROM LiveSession l
JOIN Creator c ON l.creator_id = c.creator_id
JOIN Studio s ON l.studio_id = s.studio_id
JOIN Payment p ON l.session_id = p.session_id;

-- Liệt kê tất cả studio và số lần được sử dụng (kể cả studio chưa từng được thuê)
SELECT s.studio_id, s.studio_name, COUNT(l.session_id) AS usage_count
FROM Studio s
LEFT JOIN LiveSession l ON s.studio_id = l.studio_id
GROUP BY s.studio_id, s.studio_name;

-- Tính tổng doanh thu theo từng payment_method
SELECT payment_method, SUM(payment_amount) AS total_revenue
FROM Payment
GROUP BY payment_method;

-- Thống kê số session của mỗi creator chỉ hiển thị creator có từ 2 session trở lên 
SELECT c.creator_id, c.creator_name, COUNT(l.session_id) AS session_count
FROM Creator c
JOIN LiveSession l ON c.creator_id = l.creator_id
GROUP BY c.creator_id, c.creator_name
HAVING session_count >= 2;

-- Lấy studio có hourly_price cao hơn mức trung bình của tất cả studio 
SELECT * FROM Studio 
WHERE hourly_price > (SELECT AVG(hourly_price) FROM Studio);

-- Hiển thị creator_name, creator_email của những creator đã từng livestream tại Studio B
SELECT DISTINCT c.creator_name, c.creator_email
FROM Creator c
JOIN LiveSession l ON c.creator_id = l.creator_id
JOIN Studio s ON l.studio_id = s.studio_id
WHERE s.studio_name = 'Studio B';

