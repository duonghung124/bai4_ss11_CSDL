CREATE DATABASE IF NOT EXISTS RikkeiClinicDB;
USE RikkeiClinicDB;

CREATE TABLE IF NOT EXISTS Patients (
    patient_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100),
    phone VARCHAR(15) UNIQUE
);

CREATE TABLE IF NOT EXISTS Patient_Invoices (
    invoice_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT,
    total_due DECIMAL(18,2),
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

DROP PROCEDURE IF EXISTS GetPatientDebt;

DELIMITER //

CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_debt DECIMAL(18,2),
    OUT p_status_message VARCHAR(255)
)
BEGIN
    
    SET p_total_debt = 0;

    IF p_patient_id IS NULL AND (p_phone IS NULL OR p_phone = '') THEN
        SET p_status_message = 'Lỗi: Vui lòng nhập ID hoặc Số điện thoại để tra cứu';
    
    ELSE
       
        SELECT SUM(pi.total_due) INTO p_total_debt
        FROM Patients p
        LEFT JOIN Patient_Invoices pi ON p.patient_id = pi.patient_id
        WHERE (p_patient_id IS NOT NULL AND p.patient_id = p_patient_id)
           OR (p_patient_id IS NULL AND p.phone = p_phone);

        IF EXISTS (
            SELECT 1 FROM Patients p 
            WHERE (p_patient_id IS NOT NULL AND p.patient_id = p_patient_id)
               OR (p_patient_id IS NULL AND p.phone = p_phone)
        ) THEN
            SET p_status_message = 'Tra cứu thành công';
            SET p_total_debt = IFNULL(p_total_debt, 0); 
        ELSE
            SET p_total_debt = 0;
            SET p_status_message = 'Thông báo: Không tìm thấy bệnh nhân trong hệ thống';
        END IF;
    END IF;
END //

DELIMITER ;


INSERT INTO Patients (patient_id, full_name, phone) VALUES (1, 'Nguyen Van A', '0912222333');
INSERT INTO Patient_Invoices (patient_id, total_due) VALUES (1, 500000.00), (1, 250000.00);


SET @debt = 0;
SET @msg = '';

CALL GetPatientDebt(1, NULL, @debt, @msg);
SELECT @debt AS Debt, @msg AS Status;

CALL GetPatientDebt(NULL, '0912222333', @debt, @msg);
SELECT @debt AS Debt, @msg AS Status;

CALL GetPatientDebt(NULL, NULL, @debt, @msg);
SELECT @debt AS Debt, @msg AS Status;

CALL GetPatientDebt(999, '000000000', @debt, @msg);
SELECT @debt AS Debt, @msg AS Status;