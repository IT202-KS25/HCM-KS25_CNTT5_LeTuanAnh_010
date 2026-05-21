CREATE DATABASE Insurance_Management;
USE Insurance_Management;

CREATE TABLE Customers (
	customer_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    phone_number CHAR(15) NOT NULL UNIQUE,
    email VARCHAR(255) NOT NULL,
    join_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Insurance_Packages (
	package_id VARCHAR(10) PRIMARY KEY,
    package_name VARCHAR(50) NOT NULL,
    max_limit DECIMAL(18, 2) NOT NULL,
    base_premium DECIMAL(18, 2) NOT NULL,
 
	CONSTRAINT ck_max_limit CHECK (max_limit > 0),
	CONSTRAINT ck_base_premium CHECK (base_premium > 0)
);

CREATE TABLE Policies (
	policy_id VARCHAR(10) PRIMARY KEY,
    customer_id VARCHAR(10) NOT NULL,
    package_id VARCHAR(10) NOT NULL,
    start_date TIMESTAMP NOT NULL,
    end_date TIMESTAMP NOT NULL,
    status VARCHAR(50) NOT NULL ,
    
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON DELETE CASCADE ON UPDATE CASCADE,
	FOREIGN KEY (package_id) REFERENCES Insurance_Packages(package_id) ON DELETE CASCADE ON UPDATE CASCADE,
    
    CONSTRAINT ck_end_date CHECK (end_date > start_date),
	CONSTRAINT ck_status_policies CHECK (status IN ('Active', 'Expired', 'Cancelled'))

);

CREATE TABLE Claims (
    claim_id VARCHAR(10) PRIMARY KEY,
    policy_id VARCHAR(10) NOT NULL,
    claim_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    claim_amount DECIMAL(18, 2) NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'Pending',
    
    FOREIGN KEY (policy_id) REFERENCES Policies(policy_id),
	
    CONSTRAINT ck_claim_amount CHECK (claim_amount > 0),
    CONSTRAINT ck_status_claims CHECK (status IN ('Pending', 'Approved', 'Rejected'))
);

CREATE TABLE Claim_Processing_Log (
	log_id VARCHAR(10) PRIMARY KEY,
    claim_id VARCHAR(10) NOT NULL,
    action_detail TEXT NOT NULL,
    recorded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    processor VARCHAR(255) NOT NULL,
    
    FOREIGN KEY (claim_id) REFERENCES Claims(claim_id)
);

INSERT INTO Customers (customer_id, full_name, phone_number, email, join_date) 
VALUES 
('C001', 'Nguyen Hoang Long', '0901112223', 'long.nh@gmail.com', '2024-01-15'),
('C002', 'Tran Thi Kim Anh', '0988877766', 'anh.tk@yahoo.com', '2024-03-10'),
('C003', 'Le Hoang Nam', '0903334445', 'nam.lh@outlook.com', '2025-05-20'),
('C004', 'Pham Minh Duc', '0355556667', 'duc.pm@gmail.com', '2025-08-12'),
('C005', 'Hoang Thu Thao', '0779998881', 'thao.ht@gmail.com', '2026-01-01');

INSERT INTO Insurance_Packages (package_id, package_name, max_limit, base_premium) 
VALUES 
('PKG01', 'Bảo hiểm Sức khỏe Gold', 500000000, 5000000),
('PKG02', 'Bảo hiểm Ô tô Liberty', 1000000000, 15000000),
('PKG03', 'Bảo hiểm Nhân thọ An Bình', 2000000000, 25000000),
('PKG04', 'Bảo hiểm Du lịch Quốc tế', 100000000, 1000000),
('PKG05', 'Bảo hiểm Tai nạn 24/7', 200000000, 2500000);

INSERT INTO Policies (policy_id, customer_id, package_id, start_date, end_date, status) 
VALUES 
('POL101', 'C001', 'PKG01', '2024-01-15', '2025-01-15', 'Expired'),
('POL102', 'C002', 'PKG02', '2024-03-10', '2026-03-10', 'Active'),
('POL103', 'C003', 'PKG03', '2025-05-20', '2035-05-20', 'Active'),
('POL104', 'C004', 'PKG04', '2025-08-12', '2025-09-12', 'Expired'),
('POL105', 'C005', 'PKG05', '2026-01-01', '2027-01-01', 'Active');


INSERT INTO Claims (claim_id, policy_id, claim_date, claim_amount, status) 
VALUES 
('CLM901', 'POL102', '2024-06-15', 12000000, 'Approved'),
('CLM902', 'POL103', '2025-10-20', 50000000, 'Pending'),
('CLM903', 'POL101', '2024-11-05', 5500000, 'Approved'),
('CLM904', 'POL105', '2026-01-15', 2000000, 'Rejected'),
('CLM905', 'POL102', '2025-02-10', 120000000, 'Approved');


INSERT INTO Claim_Processing_Log (log_id, claim_id, action_detail, recorded_at, processor) 
VALUES 
('L001', 'CLM901', 'Đã nhận hồ sơ hiện trường', '2024-06-15 09:00', 'Admin_01'),
('L002', 'CLM901', 'Chấp nhận bồi thường xe tai nạn', '2024-06-20 14:30', 'Admin_01'),
('L003', 'CLM902', 'Đang thẩm định hồ sơ bệnh án', '2025-10-21 10:00', 'Admin_02'),
('L004', 'CLM904', 'Từ chối do lỗi cố ý của khách hàng', '2026-01-16 16:00', 'Admin_03'),
('L005', 'CLM905', 'Đã thanh toán qua chuyển khoản', '2025-02-15 08:30', 'Accountant_01');

-- PHẦN 1.3: CẬP NHẬT & XÓA DỮ LIỆU
-- Câu 1: Viết câu lệnh tăng chi phí bảo hiểm cơ bản thêm 15% cho các gói bảo hiểm có mức chi trả(max_limit) trên 500000000 VNĐ
UPDATE Insurance_Packages
SET base_premium = base_premium * 1.15
WHERE max_limit > 500000000;

-- Câu 2: Viết câu lệnh xóa các nhật ký bồi thường được ghi nhận trước ngày 2025-06-20
DELETE FROM Claim_Processing_Log 
WHERE recorded_at < '2025-06-20';


-- CÂU 1: Liệt kê thông tin các hợp đồng có trạng thái 'Active' và có ngày kết thúc trong năm 2026
SELECT * 
FROM Policies
WHERE status = 'Active' AND YEAR(end_date) = 2026;

-- CÂU 2: Lấy thông tin khách hàng có tên chứa chữ 'Hoàng' và tham gia bảo hiểm từ năm 2025 trở lại đây
SELECT * 
FROM Customers
WHERE full_name LIKE 'Hoang%' AND YEAR(join_date) > 2025;

-- CÂU 3: Sắp xếp theo cột claim_amount giảm dần, bỏ qua bản ghi đầu tiên, lấy 3 bản ghi tiếp theo
SELECT *
FROM Claims
ORDER BY claim_amount DESC
LIMIT 3 OFFSET 1;


-- CÂU 1: Sử dụng LEFT JOIN để hiển thị hợp đồng chưa có yêu cầu bồi thường
SELECT c.full_name, ip.package_id, p.start_date, cl.claim_amount
FROM policies p
LEFT JOIN customers c ON c.customer_id = p.customer_id
LEFT JOIN insurance_packages ip ON ip.package_id = p.package_id
LEFT JOIN claims cl ON cl.policy_id = p.policy_id;

-- Câu 2: 
SELECT c.customer_id, c.full_name, SUM(cl.claim_amount) AS Total_Amount
FROM claims cl
JOIN policies p ON p.policy_id = cl.policy_id
JOIN customers c ON c.customer_id = p.customer_id
WHERE cl.status = 'Approved'
GROUP BY c.full_name, c.customer_id
HAVING Total_Amount > 50000000;

-- Câu 3: 
SELECT * FROM 
(SELECT p.package_id, ip.package_name, COUNT(customer_id) AS Quantity_Register
	FROM policies p 
	JOIN insurance_packages ip ON ip.package_id = p.package_id
	GROUP BY package_id
	ORDER BY Quantity_Register DESC) AS TEMP
LIMIT 1;



-- CÂU 1: Tạo composit index trên bảng Policies
CREATE INDEX idx_policy_status ON Policies (status, start_date);

-- CÂU 2: Tạo View hiển thị thông tin
CREATE VIEW vw_customer_summary AS
SELECT c.full_name, COUNT(p.policy_id) AS Policy_Owner_Qantity, SUM(ip.base_premium) AS Total_Must_Pay
FROM policies p
JOIN insurance_packages ip ON ip.package_id = p.package_id
JOIN customers c ON c.customer_id = p.customer_id
GROUP BY c.full_name;



-- Câu 1:



-- CÂU 2:
 DELIMITER //
CREATE TRIGGER tg_prevent_delete_active_policy
BEFORE DELETE ON policies
FOR EACH ROW
BEGIN 

	IF OLD.status = 'Active' THEN 
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Không thể xóa hồ sơ có trạng thái "Active"!';
	END IF;

END //

 DELIMITER ;
 
 
 -- Câu 1: 
 drop  PROCEDURE sp_check_claim_limit
 DELIMITER //
 CREATE PROCEDURE sp_check_claim_limit (
 IN sp_claim_id VARCHAR(10),
 OUT message VARCHAR(50)
 )
 BEGIN
	DECLARE sp_claim_amount DECIMAL(18,2);
    DECLARE sp_max_limit DECIMAL(18, 2);
    
    SELECT cl.claim_amount 
    INTO sp_claim_amount
    FROM policies p
    JOIN claims cl ON cl.policy_id = p.policy_id 
    JOIN insurance_packages ip ON ip.package_id = p.package_id
    WHERE cl.claim_id = sp_claim_id;
    
	SELECT ip.max_limit 
    INTO sp_claim_amount
    FROM policies p
    JOIN claims cl ON cl.policy_id = p.policy_id 
    JOIN insurance_packages ip ON ip.package_id = p.package_id
    WHERE cl.claim_id = sp_claim_id;
    
    IF sp_claim_amount > sp_max_limit THEN
		SET message = 'Exceeded';
	ELSEIF sp_claim_amount <= sp_max_limit THEN
		SET message = 'Valid';
	END IF;
 
 END //
 
 DELIMITER ;
 
 CALL sp_check_claim_limit ('CLM901', @message);
 SELECT @message;

 









