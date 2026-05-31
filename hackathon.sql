CREATE DATABASE IF NOT EXISTS livestream_db;
USE livestream_db;

-- Câu 1: Tạo bảngs

-- Bảng Creator: lưu thông tin các nhà sáng tạo nội dung
CREATE TABLE Creator (
    creator_id       VARCHAR(5)   NOT NULL,
    creator_name     VARCHAR(100) NOT NULL,
    creator_email    VARCHAR(100) NOT NULL UNIQUE,
    creator_phone    VARCHAR(15)  NOT NULL UNIQUE,
    creator_platform VARCHAR(50)  NOT NULL,
    PRIMARY KEY (creator_id)
);

-- Bảng Studio: lưu thông tin các phòng thu
CREATE TABLE Studio (
    studio_id       VARCHAR(5)     NOT NULL,
    studio_name     VARCHAR(100)   NOT NULL,
    studio_location VARCHAR(100)   NOT NULL,
    hourly_price    DECIMAL(10,2)  NOT NULL,
    studio_status   VARCHAR(20)    NOT NULL,
    PRIMARY KEY (studio_id)
);

-- Bảng LiveSession: lưu thông tin các phiên livestream

CREATE TABLE LiveSession (
    session_id     INT         NOT NULL AUTO_INCREMENT,
    creator_id     VARCHAR(5)  NOT NULL,
    studio_id      VARCHAR(5)  NOT NULL,
    session_date   DATE        NOT NULL,
    duration_hours INT         NOT NULL,
    PRIMARY KEY (session_id),
    CONSTRAINT fk_session_creator FOREIGN KEY (creator_id) REFERENCES Creator(creator_id),
    CONSTRAINT fk_session_studio  FOREIGN KEY (studio_id)  REFERENCES Studio(studio_id)
);

-- Bảng Payment: lưu thông tin thanh toán

CREATE TABLE Payment (
    payment_id     INT            NOT NULL AUTO_INCREMENT,
    session_id     INT            NOT NULL,
    payment_method VARCHAR(50)    NOT NULL,
    payment_amount DECIMAL(10,2)  NOT NULL,
    payment_date   DATE           NOT NULL,
    PRIMARY KEY (payment_id),
    CONSTRAINT fk_payment_session FOREIGN KEY (session_id) REFERENCES LiveSession(session_id)
);

-- Câu 2: Chèn dữ liệu vào 4 bảng


-- Thêm dữ liệu vào bảng Creator
INSERT INTO Creator (creator_id, creator_name, creator_email, creator_phone, creator_platform) VALUES
('CR01', 'Nguyen Van A', 'a@live.com', '0901111111', 'Tiktok'),
('CR02', 'Tran Thi B',   'b@live.com', '0902222222', 'Youtube'),
('CR03', 'Le Minh C',    'c@live.com', '0903333333', 'Facebook'),
('CR04', 'Pham Thi D',   'd@live.com', '0904444444', 'Tiktok'),
('CR05', 'Vu Hoang E',   'e@live.com', '0905555555', 'Shopee live');

-- Thêm dữ liệu vào bảng Studio
INSERT INTO Studio (studio_id, studio_name, studio_location, hourly_price, studio_status) VALUES
('ST01', 'Studio A', 'Ha Noi',  20.00, 'Available'),
('ST02', 'Studio B', 'HCM',     25.00, 'Available'),
('ST03', 'Studio C', 'Danang',  30.00, 'Booked'),
('ST04', 'Studio D', 'Ha Noi',  22.00, 'Available'),
('ST05', 'Studio E', 'Can Tho', 18.00, 'Maintenance');

-- Thêm dữ liệu vào bảng LiveSession
INSERT INTO LiveSession (session_id, creator_id, studio_id, session_date, duration_hours) VALUES
(1, 'CR01', 'ST01', '2025-05-01', 3),
(2, 'CR02', 'ST02', '2025-05-02', 4),
(3, 'CR03', 'ST03', '2025-05-03', 2),
(4, 'CR01', 'ST04', '2025-05-04', 5),
(5, 'CR05', 'ST02', '2025-05-05', 1);

-- Thêm dữ liệu vào bảng Payment
INSERT INTO Payment (payment_id, session_id, payment_method, payment_amount, payment_date) VALUES
(1, 1, 'Cash',          60.00,  '2025-05-01'),
(2, 2, 'Credit Card',   100.00, '2025-05-02'),
(3, 3, 'Bank Transfer', 60.00,  '2025-05-03'),
(4, 4, 'Credit Card',   110.00, '2025-05-04'),
(5, 5, 'Cash',          25.00,  '2025-05-05');

-- Câu 3: Cập nhật creator_platform của CR03 thành 'YouTube'

UPDATE Creator
SET creator_platform = 'YouTube'
WHERE creator_id = 'CR03';

-- Câu 4: Studio ST05 hoạt động trở lại:
--        - Cập nhật studio_status = 'Available'
--        - Giảm hourly_price xuống 10%

UPDATE Studio
SET studio_status = 'Available',
    hourly_price  = hourly_price * 0.9
WHERE studio_id = 'ST05';

-- Câu 5: Xóa payment có payment_method = 'Cash'
--        và payment_date trước ngày 2025-05-03

DELETE FROM Payment
WHERE payment_method = 'Cash'
  AND payment_date < '2025-05-03';

-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN


-- Câu 6: Liệt kê studio có status = 'Available' và hourly_price > 20

SELECT *
FROM Studio
WHERE studio_status = 'Available'
  AND hourly_price > 20;

-- Câu 7: Lấy thông tin creator có nền tảng là TikTok

SELECT creator_name, creator_phone
FROM Creator
WHERE creator_platform = 'Tiktok';

-- Câu 8: Danh sách studio sắp xếp theo hourly_price giảm dần

SELECT studio_id, studio_name, hourly_price
FROM Studio
ORDER BY hourly_price DESC;

-- Câu 9: Lấy 3 payment đầu tiên có payment_method = 'Credit Card'


SELECT *
FROM Payment
WHERE payment_method = 'Credit Card'
LIMIT 3;

-- Câu 10: Danh sách creator 

SELECT creator_id, creator_name
FROM Creator
LIMIT 2 OFFSET 2;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO
-- Câu 1: Danh sách livestream 

SELECT
    ls.session_id,
    c.creator_name,
    s.studio_name,
    ls.duration_hours,
    p.payment_amount
FROM LiveSession ls
JOIN Creator c  ON ls.creator_id = c.creator_id
JOIN Studio  s  ON ls.studio_id  = s.studio_id
JOIN Payment p  ON ls.session_id = p.session_id;

-- Câu 2: Liệt kê tất cả studio và số lần được sử dụng

SELECT
    s.studio_id,
    s.studio_name,
    COUNT(ls.session_id) AS so_lan_su_dung
FROM Studio s
LEFT JOIN LiveSession ls ON s.studio_id = ls.studio_id
GROUP BY s.studio_id, s.studio_name
ORDER BY so_lan_su_dung DESC;

-- Câu 3: Tính tổng doanh thu theo từng payment_method

SELECT
    payment_method,
    SUM(payment_amount) AS tong_doanh_thu
FROM Payment
GROUP BY payment_method
ORDER BY tong_doanh_thu DESC;

-- Câu 4: Thống kê số session của mỗi creator,
--        chỉ hiển thị creator có từ 2 session trở lên

SELECT
    c.creator_id,
    c.creator_name,
    COUNT(ls.session_id) AS so_session
FROM Creator c
JOIN LiveSession ls ON c.creator_id = ls.creator_id
GROUP BY c.creator_id, c.creator_name
HAVING COUNT(ls.session_id) >= 2
ORDER BY so_session DESC;

-- Câu 5: Lấy studio có hourly_price cao hơn mức trung bình
--        của tất cả studio 

SELECT studio_id, studio_name, hourly_price
FROM Studio
WHERE hourly_price > (
    SELECT AVG(hourly_price)
    FROM Studio
)
ORDER BY hourly_price DESC;


-- Câu 6: Hiển thị creator_name, creator_email của những creator
--        đã từng livestream tại Studio B

SELECT DISTINCT
    c.creator_name,
    c.creator_email
FROM Creator c
JOIN LiveSession ls ON c.creator_id = ls.creator_id
JOIN Studio      s  ON ls.studio_id  = s.studio_id
WHERE s.studio_name = 'Studio B';

-- Câu 7: Báo cáo tổng hợp 

SELECT
    ls.session_id,
    c.creator_name,
    s.studio_name,
    p.payment_method,
    p.payment_amount
FROM LiveSession ls
JOIN Creator c  ON ls.creator_id = c.creator_id
JOIN Studio  s  ON ls.studio_id  = s.studio_id
JOIN Payment p  ON ls.session_id = p.session_id
ORDER BY ls.session_id;

