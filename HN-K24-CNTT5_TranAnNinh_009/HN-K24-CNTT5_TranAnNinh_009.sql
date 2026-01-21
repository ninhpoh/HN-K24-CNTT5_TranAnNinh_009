CREATE DATABASE K24_AnNinh_009;
USE K24_AnNinh_009;

-- cac bang du lieu
CREATE TABLE Shippers (
	shipper_id int PRIMARY KEY AUTO_INCREMENT,
    shipper_name VARCHAR(255) NOT NULL,
    phone VARCHAR(10) UNIQUE,
    driver_license VARCHAR(255) NOT NULL,
    ratting FLOAT DEFAULT 5.0
);

CREATE TABLE Vehicle_Details (
	vehicle_id int PRIMARY KEY,
    shipper_id int,
    license_plate VARCHAR(255) UNIQUE,
    vehicle_type VARCHAR(255),
    payload int CHECK (payload > 0),
    CONSTRAINT FK_Vehicle_Details_Shippers FOREIGN KEY (shipper_id) REFERENCES Shippers(shipper_id)
);

CREATE TABLE Shipments (
	shipment_id int PRIMARY KEY,
    shipment_name VARCHAR(255) not null,
    real_weight FLOAT CHECK (real_weight > 0),
    shipment_value DOUBLE,
    status VARCHAR(255)
);

CREATE TABLE Delivery_Orders (
	orders_id int PRIMARY key,
    shipment_id int,
    shipper_id int,
    coordination_time DATETIME DEFAULT NOW(),
    shipping_fee DOUBLE,
    status VARCHAR(255),
    CONSTRAINT FK_Delivery_Orders_Shipments FOREIGN KEY (shipment_id) REFERENCES Shipments(shipment_id),
	CONSTRAINT FK_Delivery_Orders_Shippers FOREIGN KEY (shipper_id) REFERENCES Shippers(shipper_id)
);

CREATE TABLE Delivery_Log (
	log_id int PRIMARY KEY AUTO_INCREMENT,
    orders_id int,
    current_location VARCHAR(255),
    Time_recording DATETIME,
    note VARCHAR(255),
	CONSTRAINT FK_Delivery_Log_Delivery_Orders FOREIGN KEY (orders_id) REFERENCES Delivery_Orders(orders_id)
);

-- du lieu mau
INSERT Shippers ( shipper_name, phone,driver_license,ratting) VALUE
	('Nguyen Van An','0901234567','C',4.8),
    ('Tran Thi Binh','0912345678','A2',5.0),
    ('Le Hoang Nam','0983456789','FC',4.2),
    ('Pham Minh Duc','0354567890','B2',4.9),
    ('Hoang Quoc Viet','0775678901','C',4.7);
    
INSERT Vehicle_Details () VALUES
	(101,1,'29C-123.45','Tải',3500),
	(102,2,'59A-888.88','Xe máy',500),
	(103,3,'15R-999.99','Container',32000),
	(104,4,'30F-111.22','Tải',1500),
	(105,5,'43C-444.55','Tải',5000);
    
INSERT Shipments () values
	(5001,'Smart TV Samsung 55 inch',25.5,15000000,'In Transit'),
    (5002,'Laptop Dell XPS',2.0,35000000,'Delivered'),
    (5003,'Máy nén khí công nghiệp',450.0,120000000,'In Transit'),
    (5004,'Thùng trái cây nhập khẩu',15.0,250000,'Returned'),
    (5005,'Máy giặt LG Inverter',70.0,9500000,'In Transit');
    
INSERT Delivery_Orders () values
	(9001,5001,1,'2024-05-20 08:00:00',2000000,'Processing'),
	(9002,5002,2,'2024-05-20 09:30:00',3500000,'Finished'),
    (9003,5003,3,'2024-05-20 10:15:00',2500000,'Processing'),
    (9004,5004,5,'2024-05-21 07:00:00',1500000,'Finished'),
    (9005,5005,4,'2024-05-21 08:45:00',2500000,'Pending');

INSERT Delivery_Log ( orders_id ,current_location, Time_recording, note) value
	(9001,'Kho tổng (Hà Nội)','2021-05-15 08:15:00','Rời kho'),
	(9001,'Trạm thu phí Phủ Lý','2021-05-17 10:00:00','Đang giao'),
    (9002,'Quận 1, TP.HCM','2024-05-19 10:30:00','Đã đến điểm đích'),
    (9003,'Cảng Hải Phòng','2024-05-20 11:00:00','Rời kho'),
    (9004,'Kho hoàn hàng (Đà Nẵng)','2024-05-21 14:00:00','Đã nhập kho trả hàng');
    
--  TRUY VẤN DỮ LIỆU CƠ BẢN
--  Liệt kê danh sách các phương tiện Biển số xe, Loại xe, Trọng tải tối đa có trọng tải trên 5.000kg hoặc thuộc loại xe 'Container' nhưng có trọng tải dưới 2.000kg.
SELECT license_plate, vehicle_type,payload FROM Vehicle_Details
WHERE payload > 5000 or payload < 2000 and vehicle_type like 'Container';

--  Lấy Họ tên, Số điện thoại của tài xế có Điểm đánh giá từ 4.5 đến 5.0 và Số điện thoại bắt đầu bằng '090'
SELECT shipper_name, phone, ratting FROM Shippers
WHERE ratting BETWEEN 4.5 AND 5.0 AND phone like '090%';

-- Viết truy vấn để hiển thị danh sách các vận đơn ở trang thứ 2(giả sử mỗi trang có 2 đơn), với điều kiện danh sách gốc được sắp xếp giảm dần theo Giá trị hàng hóa..
SELECT * FROM Shipments
ORDER BY shipment_value DESC
LIMIT 2 OFFSET 0 ;

-- TRUY VẤN DỮ LIỆU NÂNG CAO
--  Viết lệnh hiển thị thông tin đơn hàng gồm: Họ tên tài xế, Mã vận đơn, Tên hàng hóa, Phí vận chuyển và Ngày điều phối.
SELECT s.shipper_name, d.shipment_id, sm.shipment_name, d.shipping_fee, d.coordination_time FROM Delivery_Orders d
JOIN Shippers s on s.shipper_id = d.shipper_id
JOIN Shipments sm on sm.shipment_id = d.shipment_id;

-- Tính tổng Phí vận chuyển của mỗi tài xế. Chỉ lấy các tài xế có tổng Phí vận chuyển lớn hơn 3.000.000 VNĐ
SELECT s.shipper_name, sum(d.shipping_fee) FROM Delivery_Orders d
JOIN Shippers s on s.shipper_id = d.shipper_id
HAVING sum(d.shipping_fee) > 3000000;

-- Tìm thông tin những tài xế có trung bình Điểm đánh giá cao nhất.
