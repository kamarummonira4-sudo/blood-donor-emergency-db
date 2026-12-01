-- =====================================================
-- BLOOD DONOR AND EMERGENCY MANAGEMENT SYSTEM
-- Database Project (MySQL)
-- =====================================================

DROP DATABASE IF EXISTS blood_bank;
CREATE DATABASE blood_bank;
USE blood_bank;

-- -----------------------------------------------------
-- 0. CREATE USER (requires root/admin login)
-- -----------------------------------------------------

DROP USER IF EXISTS 'blood_admin'@'localhost';
CREATE USER 'blood_admin'@'localhost' IDENTIFIED BY 'Admin@123';
GRANT ALL PRIVILEGES ON blood_bank.* TO 'blood_admin'@'localhost';
FLUSH PRIVILEGES;

-- Check: SHOW GRANTS FOR 'blood_admin'@'localhost';

-- -----------------------------------------------------
-- 1. TABLES (DDL)
-- -----------------------------------------------------

CREATE TABLE blood_group (
    group_id    INT PRIMARY KEY AUTO_INCREMENT,
    group_name  VARCHAR(3) NOT NULL UNIQUE      -- A+, A-, B+, B-, AB+, AB-, O+, O-
);

CREATE TABLE donor (
    donor_id            INT PRIMARY KEY AUTO_INCREMENT,
    name                VARCHAR(100) NOT NULL,
    gender              ENUM('Male','Female','Other') NOT NULL,
    dob                 DATE NOT NULL,
    phone               VARCHAR(15) NOT NULL UNIQUE,
    email               VARCHAR(100),
    city                VARCHAR(50) NOT NULL,
    group_id            INT NOT NULL,
    last_donation_date  DATE,
    is_available        BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (group_id) REFERENCES blood_group(group_id)
);

CREATE TABLE hospital (
    hospital_id  INT PRIMARY KEY AUTO_INCREMENT,
    name         VARCHAR(100) NOT NULL,
    city         VARCHAR(50) NOT NULL,
    address      VARCHAR(200),
    phone        VARCHAR(15) NOT NULL
);

CREATE TABLE patient (
    patient_id   INT PRIMARY KEY AUTO_INCREMENT,
    name         VARCHAR(100) NOT NULL,
    age          INT CHECK (age > 0),
    gender       ENUM('Male','Female','Other') NOT NULL,
    phone        VARCHAR(15),
    group_id     INT NOT NULL,
    hospital_id  INT NOT NULL,
    FOREIGN KEY (group_id)    REFERENCES blood_group(group_id),
    FOREIGN KEY (hospital_id) REFERENCES hospital(hospital_id)
);

CREATE TABLE blood_stock (
    hospital_id      INT,
    group_id         INT,
    units_available  INT NOT NULL DEFAULT 0 CHECK (units_available >= 0),
    PRIMARY KEY (hospital_id, group_id),
    FOREIGN KEY (hospital_id) REFERENCES hospital(hospital_id),
    FOREIGN KEY (group_id)    REFERENCES blood_group(group_id)
);

CREATE TABLE blood_request (
    request_id     INT PRIMARY KEY AUTO_INCREMENT,
    patient_id     INT NOT NULL,
    hospital_id    INT NOT NULL,
    group_id       INT NOT NULL,
    units_needed   INT NOT NULL CHECK (units_needed > 0),
    urgency        ENUM('Normal','Urgent','Critical') NOT NULL DEFAULT 'Normal',
    status         ENUM('Pending','Fulfilled','Cancelled') NOT NULL DEFAULT 'Pending',
    request_date   DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id)  REFERENCES patient(patient_id),
    FOREIGN KEY (hospital_id) REFERENCES hospital(hospital_id),
    FOREIGN KEY (group_id)    REFERENCES blood_group(group_id)
);

CREATE TABLE donation (
    donation_id    INT PRIMARY KEY AUTO_INCREMENT,
    donor_id       INT NOT NULL,
    hospital_id    INT NOT NULL,
    request_id     INT NULL,                    -- NULL = regular donation, not for a specific request
    donation_date  DATE NOT NULL,
    units          INT NOT NULL DEFAULT 1,
    FOREIGN KEY (donor_id)    REFERENCES donor(donor_id),
    FOREIGN KEY (hospital_id) REFERENCES hospital(hospital_id),
    FOREIGN KEY (request_id)  REFERENCES blood_request(request_id)
);

-- -----------------------------------------------------
-- 2. SAMPLE DATA (DML)
-- -----------------------------------------------------

INSERT INTO blood_group (group_name) VALUES
('A+'),('A-'),('B+'),('B-'),('AB+'),('AB-'),('O+'),('O-');

INSERT INTO hospital (name, city, address, phone) VALUES
('Dhaka Medical College Hospital', 'Dhaka',       'Secretariat Rd',  '01700000001'),
('Square Hospital',               'Dhaka',       'Panthapath',      '01700000002'),
('Chattogram Medical College',    'Chattogram',  'K.B. Fazlul Rd',  '01700000003'),
('Rajshahi Medical College',      'Rajshahi',    'Laxmipur',        '01700000004');

INSERT INTO donor (name, gender, dob, phone, email, city, group_id, last_donation_date, is_available) VALUES
('Rahim Uddin',   'Male',   '1999-03-12', '01811111111', 'rahim@mail.com',  'Dhaka',      7, '2026-05-10', TRUE),
('Karim Hossain', 'Male',   '1997-07-22', '01822222222', 'karim@mail.com',  'Dhaka',      1, '2026-10-20', TRUE),
('Nusrat Jahan',  'Female', '2000-01-05', '01833333333', 'nusrat@mail.com', 'Chattogram', 3, NULL,         TRUE),
('Sakib Ahmed',   'Male',   '1995-11-30', '01844444444', 'sakib@mail.com',  'Dhaka',      8, '2026-06-01', TRUE),
('Tania Akter',   'Female', '1998-09-18', '01855555555', 'tania@mail.com',  'Rajshahi',   5, '2026-03-15', FALSE),
('Imran Khan',    'Male',   '1996-04-25', '01866666666', 'imran@mail.com',  'Dhaka',      7, '2026-02-01', TRUE);

INSERT INTO patient (name, age, gender, phone, group_id, hospital_id) VALUES
('Abdul Malek', 55, 'Male',   '01911111111', 7, 1),
('Fatema Begum', 32, 'Female', '01922222222', 8, 2),
('Rubel Mia',    24, 'Male',   '01933333333', 3, 3);

INSERT INTO blood_stock (hospital_id, group_id, units_available) VALUES
(1, 7, 5), (1, 8, 1), (2, 7, 3), (2, 8, 0), (3, 3, 2), (4, 5, 4);

INSERT INTO blood_request (patient_id, hospital_id, group_id, units_needed, urgency, status) VALUES
(1, 1, 7, 2, 'Critical', 'Pending'),
(2, 2, 8, 3, 'Urgent',   'Pending'),
(3, 3, 3, 1, 'Normal',   'Fulfilled');

INSERT INTO donation (donor_id, hospital_id, request_id, donation_date, units) VALUES
(1, 1, NULL, '2026-05-10', 1),
(4, 2, NULL, '2026-06-01', 1),
(2, 1, 1,    '2026-10-20', 1),
(3, 3, 3,    '2026-08-14', 1);

-- -----------------------------------------------------
-- 3. QUERIES
-- -----------------------------------------------------

-- Q1: All donors with blood group name
SELECT d.donor_id, d.name, bg.group_name, d.city, d.phone
FROM donor d
JOIN blood_group bg ON d.group_id = bg.group_id;

-- Q2: Eligible donors for O+ in Dhaka (available and last donation 90+ days ago or never)
SELECT d.name, d.phone, d.last_donation_date
FROM donor d
JOIN blood_group bg ON d.group_id = bg.group_id
WHERE bg.group_name = 'O+'
  AND d.city = 'Dhaka'
  AND d.is_available = TRUE
  AND (d.last_donation_date IS NULL
       OR DATEDIFF(CURDATE(), d.last_donation_date) >= 90);

-- Q3: Emergency board: pending requests, most critical first
SELECT r.request_id, p.name AS patient, bg.group_name, r.units_needed,
       r.urgency, h.name AS hospital, r.request_date
FROM blood_request r
JOIN patient p      ON r.patient_id  = p.patient_id
JOIN blood_group bg ON r.group_id    = bg.group_id
JOIN hospital h     ON r.hospital_id = h.hospital_id
WHERE r.status = 'Pending'
ORDER BY FIELD(r.urgency, 'Critical', 'Urgent', 'Normal'), r.request_date;

-- Q4: Low stock alert (2 units or fewer)
SELECT h.name AS hospital, bg.group_name, s.units_available
FROM blood_stock s
JOIN hospital h     ON s.hospital_id = h.hospital_id
JOIN blood_group bg ON s.group_id    = bg.group_id
WHERE s.units_available <= 2
ORDER BY s.units_available;

-- Q5: Total donations per donor (GROUP BY + HAVING)
SELECT d.name, COUNT(*) AS total_donations, SUM(dn.units) AS total_units
FROM donation dn
JOIN donor d ON dn.donor_id = d.donor_id
GROUP BY d.donor_id, d.name
HAVING COUNT(*) >= 1
ORDER BY total_units DESC;

-- Q6: Donors who never donated (subquery)
SELECT name, phone
FROM donor
WHERE donor_id NOT IN (SELECT donor_id FROM donation);

-- Q7: Matching donors for a specific request (request_id = 1), same group and city as hospital
SELECT d.name, d.phone, d.city
FROM blood_request r
JOIN hospital h ON r.hospital_id = h.hospital_id
JOIN donor d    ON d.group_id = r.group_id AND d.city = h.city
WHERE r.request_id = 1
  AND d.is_available = TRUE
  AND (d.last_donation_date IS NULL
       OR DATEDIFF(CURDATE(), d.last_donation_date) >= 90);

-- Q8: Blood group wise total stock across all hospitals
SELECT bg.group_name, COALESCE(SUM(s.units_available), 0) AS total_units
FROM blood_group bg
LEFT JOIN blood_stock s ON bg.group_id = s.group_id
GROUP BY bg.group_name;

-- -----------------------------------------------------
-- 4. VIEW
-- -----------------------------------------------------

CREATE VIEW v_pending_emergency AS
SELECT r.request_id, p.name AS patient, bg.group_name, r.units_needed,
       r.urgency, h.name AS hospital, h.phone AS hospital_phone
FROM blood_request r
JOIN patient p      ON r.patient_id  = p.patient_id
JOIN blood_group bg ON r.group_id    = bg.group_id
JOIN hospital h     ON r.hospital_id = h.hospital_id
WHERE r.status = 'Pending';

-- SELECT * FROM v_pending_emergency;

-- -----------------------------------------------------
-- 5. TRIGGER: after a donation, stock +units and donor's last_donation_date updated
-- -----------------------------------------------------

DELIMITER //

CREATE TRIGGER trg_after_donation
AFTER INSERT ON donation
FOR EACH ROW
BEGIN
    DECLARE g INT;
    SELECT group_id INTO g FROM donor WHERE donor_id = NEW.donor_id;

    INSERT INTO blood_stock (hospital_id, group_id, units_available)
    VALUES (NEW.hospital_id, g, NEW.units)
    ON DUPLICATE KEY UPDATE units_available = units_available + NEW.units;

    UPDATE donor SET last_donation_date = NEW.donation_date WHERE donor_id = NEW.donor_id;
END //

-- -----------------------------------------------------
-- 6. STORED PROCEDURE: fulfill a request from hospital stock
-- -----------------------------------------------------

CREATE PROCEDURE fulfill_request(IN p_request_id INT)
BEGIN
    DECLARE v_hospital INT;
    DECLARE v_group INT;
    DECLARE v_units INT;
    DECLARE v_stock INT;

    SELECT hospital_id, group_id, units_needed
      INTO v_hospital, v_group, v_units
      FROM blood_request WHERE request_id = p_request_id AND status = 'Pending';

    SELECT units_available INTO v_stock
      FROM blood_stock WHERE hospital_id = v_hospital AND group_id = v_group;

    IF v_stock >= v_units THEN
        UPDATE blood_stock SET units_available = units_available - v_units
         WHERE hospital_id = v_hospital AND group_id = v_group;
        UPDATE blood_request SET status = 'Fulfilled' WHERE request_id = p_request_id;
        SELECT 'Request fulfilled' AS result;
    ELSE
        SELECT 'Not enough stock, contact donors' AS result;
    END IF;
END //

DELIMITER ;

-- CALL fulfill_request(1);
