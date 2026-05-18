CREATE DATABASE bai3_ss14_db;

USE bai3_ss14_db;

-- 1. Bảng Bệnh nhân (Patients)
CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    date_of_birth DATE
);

-- 7. Bảng Kho Thuốc (Medicines)
CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(18,2) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

-- 8. Bảng Công nợ Bệnh nhân (Patient_Invoices)
CREATE TABLE Patient_Invoices (
    patient_id INT PRIMARY KEY,
    total_due DECIMAL(18,2) NOT NULL DEFAULT 0,
    last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

-- Chèn Bệnh nhân
INSERT INTO Patients (patient_id, full_name, phone, date_of_birth) VALUES
(1, 'Nguyen Van An', '0901111222', '1990-05-15'),
(2, 'Tran Thi Binh', '0912222333', '1985-08-20'),
(3, 'Le Hoang Cuong', '0923333444', '2000-12-01');

-- Chèn Thuốc
INSERT INTO Medicines (medicine_id, name, price, stock) VALUES
(1, 'Amoxicillin 500mg', 15000, 100),  -- Tồn kho nhiều
(2, 'Panadol Extra', 5000, 5);         -- Tồn kho ít

-- Chèn Công nợ Bệnh nhân
INSERT INTO Patient_Invoices (patient_id, total_due) VALUES
(1, 1500000.00), -- Đã sửa: Nợ 1.5tr để test bài Giải phóng giường bệnh
(2, 0),
(3, 0);

DELIMITER \\
CREATE PROCEDURE drugDispensingControl(p_patient_id INT, p_medicine_id INT, p_stock INT, 
										OUT p_message VARCHAR(255))
BEGIN

	DECLARE v_stock INT;
    DECLARE v_price INT;

	START TRANSACTION;

    SELECT stock, price 
    INTO v_stock, v_price 
    FROM Medicines 
    WHERE medicine_id = p_medicine_id;
    
    IF p_stock > v_stock THEN
		ROLLBACK;
        SET p_message = 'Lỗi: Số lượng tồn kho không đủ';
	ELSE
		UPDATE Medicines
        SET stock = stock - p_stock
        WHERE medicine_id = p_medicine_id;
        
        UPDATE Patient_Invoices
        SET total_due = total_due + (p_stock * v_price)
        WHERE patient_id = p_patient_id;
	
    COMMIT;
    
    SET p_message = 'Đã cấp phát thành công';

    END IF;
END \\ 
DELIMITER ;

CALL drugDispensingControl(1,1,50,@message);
SELECT @message;
SELECT * FROM Medicines;
SELECT * FROM Patient_Invoices;