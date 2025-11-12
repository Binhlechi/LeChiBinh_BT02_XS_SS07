-- Tạo database (nếu cần)
-- CREATE DATABASE hospital_db;

-- Tạo bảng patients (bệnh nhân)
CREATE TABLE patients (
    patient_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100),
    phone VARCHAR(20),
    city VARCHAR(50),
    symptoms TEXT[]
);

-- Tạo bảng doctors (bác sĩ)
CREATE TABLE doctors (
    doctor_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100),
    department VARCHAR(50)
);

-- Tạo bảng appointments (cuộc hẹn)
CREATE TABLE appointments (
    appointment_id SERIAL PRIMARY KEY,
    patient_id INT REFERENCES patients(patient_id),
    doctor_id INT REFERENCES doctors(doctor_id),
    appointment_date DATE,
    diagnosis VARCHAR(200),
    fee NUMERIC(10,2)
);
-- Chèn 5+ bệnh nhân
INSERT INTO patients (full_name, phone, city, symptoms) VALUES
('Nguyễn Văn An', '0901234567', 'Hà Nội', ARRAY['Sốt', 'Ho', 'Đau đầu']),
('Trần Thị Bình', '0912345678', 'TP.HCM', ARRAY['Đau bụng', 'Buồn nôn']),
('Lê Văn Cường', '0923456789', 'Hà Nội', ARRAY['Sốt', 'Mệt mỏi']),
('Phạm Thị Dung', '0934567890', 'Đà Nẵng', ARRAY['Đau đầu', 'Chóng mặt']),
('Hoàng Văn Em', '0945678901', 'TP.HCM', ARRAY['Ho', 'Khó thở']),
('Võ Thị Lan', '0956789012', 'Hà Nội', ARRAY['Đau lưng', 'Mỏi cơ']),
('Đỗ Văn Nam', '0967890123', 'Cần Thơ', ARRAY['Sốt', 'Đau họng']);

-- Chèn 5+ bác sĩ
INSERT INTO doctors (full_name, department) VALUES
('BS. Nguyễn Thị Mai', 'Nội Khoa'),
('BS. Trần Văn Hùng', 'Ngoại Khoa'),
('BS. Lê Thị Hoa', 'Nhi Khoa'),
('BS. Phạm Văn Nam', 'Tim Mạch'),
('BS. Hoàng Thị Linh', 'Nội Khoa'),
('BS. Đỗ Văn Quang', 'Tai Mũi Họng');

-- Chèn 10+ cuộc hẹn
INSERT INTO appointments (patient_id, doctor_id, appointment_date, diagnosis, fee) VALUES
(1, 1, '2025-01-15', 'Cảm cúm', 200000),
(1, 1, '2025-01-22', 'Viêm họng', 250000),
(2, 2, '2025-01-18', 'Viêm dạ dày', 350000),
(3, 5, '2025-02-05', 'Nhiễm trùng đường hô hấp', 300000),
(4, 4, '2025-02-10', 'Huyết áp cao', 400000),
(5, 1, '2025-02-15', 'Viêm phế quản', 320000),
(6, 2, '2025-03-01', 'Đau lưng', 280000),
(7, 6, '2025-03-05', 'Viêm xoang', 250000),
(1, 5, '2025-03-10', 'Khám tổng quát', 500000),
(3, 1, '2025-03-15', 'Tái khám', 150000),
(2, 2, '2025-03-20', 'Tái khám', 200000),
(4, 4, '2025-04-01', 'Kiểm tra tim mạch', 450000);
--Tạo Index để tăng tốc truy vấn
CREATE INDEX idx_patients_phone ON patients(phone);
CREATE INDEX idx_patients_city_hash ON patients USING hash(city);
CREATE INDEX idx_patients_symptoms_gin ON patients USING gin(symptoms);
CREATE INDEX idx_appointments_fee_gist ON appointments USING gist(fee);
--Tạo Clustered Index trên bảng appointments theo ngày khám
CREATE INDEX idx_appointments_date ON appointments(appointment_date);
--4. Thực hiện các truy vấn trên View:
--Tìm top 3 bệnh nhân có tổng phí khám cao nhất
-- Tạo View top 3 bệnh nhân
CREATE VIEW v_top_patients AS
SELECT 
    p.patient_id,
    p.full_name,
    p.phone,
    p.city,
    COUNT(a.appointment_id) AS total_appointments,
    SUM(a.fee) AS total_fee
FROM patients p
JOIN appointments a ON p.patient_id = a.patient_id
GROUP BY p.patient_id, p.full_name, p.phone, p.city
ORDER BY total_fee DESC
LIMIT 3;

--Tính tổng số lượt khám theo bác sĩ
CREATE VIEW v_doctor_stats AS
SELECT 
    d.doctor_id,
    d.full_name,
    d.department,
    COUNT(a.appointment_id) AS total_appointments,
    SUM(a.fee) AS total_revenue,
    AVG(a.fee) AS avg_fee_per_appointment
FROM doctors d
LEFT JOIN appointments a ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, d.full_name, d.department
ORDER BY total_appointments DESC;
--Tạo View có thể cập nhật để thay đổi city của bệnh nhân
CREATE VIEW v_patient_city AS
SELECT 
    patient_id,
    full_name,
    city
FROM patients
WITH CHECK OPTION;
-- UPDATE qua View
UPDATE v_patient_city
SET city = 'Hải Phòng'
WHERE patient_id = 1;
