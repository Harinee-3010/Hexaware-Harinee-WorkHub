CREATE DATABASE hospital_db;
USE hospital_db;

CREATE TABLE department (
    dept_id   INT AUTO_INCREMENT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE doctor (
    doctor_id   INT AUTO_INCREMENT PRIMARY KEY,
    doctor_name VARCHAR(60) NOT NULL,
    dept_id     INT NOT NULL,
    CONSTRAINT fk_doc_dept FOREIGN KEY (dept_id)
        REFERENCES department(dept_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE patient (
    patient_id   INT AUTO_INCREMENT PRIMARY KEY,
    patient_name VARCHAR(80)  NOT NULL,
    address      VARCHAR(150) NOT NULL,
    phone        VARCHAR(15)  NOT NULL
);

CREATE TABLE visit (
    visit_id     INT AUTO_INCREMENT PRIMARY KEY,
    patient_id   INT NOT NULL,
    doctor_id    INT NOT NULL,
    visit_date   DATE NOT NULL,
    diagnosis    VARCHAR(100) NOT NULL,
    prescription VARCHAR(150),
    status       VARCHAR(10) NOT NULL DEFAULT 'Open',
    CONSTRAINT chk_visit_date   CHECK (visit_date >= '2020-01-01'),
    CONSTRAINT chk_visit_status CHECK (status IN ('Open','Closed')),
    CONSTRAINT fk_visit_pat FOREIGN KEY (patient_id)
        REFERENCES patient(patient_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_visit_doc FOREIGN KEY (doctor_id)
        REFERENCES doctor(doctor_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE billing (
    bill_id   INT AUTO_INCREMENT PRIMARY KEY,
    visit_id  INT NOT NULL UNIQUE,
    amount    DECIMAL(10,2) NOT NULL,
    bill_date DATE NOT NULL,
    CONSTRAINT chk_bill_amount CHECK (amount >= 0),
    CONSTRAINT fk_bill_visit FOREIGN KEY (visit_id)
        REFERENCES visit(visit_id) ON DELETE CASCADE ON UPDATE CASCADE
);
