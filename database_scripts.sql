CREATE DATABASE access_control CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE access_control;

CREATE TABLE departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE roles (
    role_id INT AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE employees (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    department_id INT,
    FOREIGN KEY (department_id) REFERENCES departments(department_id) ON DELETE SET NULL
);

CREATE TABLE access_cards (
    card_id INT AUTO_INCREMENT PRIMARY KEY,
    card_number VARCHAR(50) NOT NULL UNIQUE,
    employee_id INT NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id) ON DELETE CASCADE
);

CREATE TABLE rooms (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    room_name VARCHAR(100) NOT NULL,
    security_level INT NOT NULL CHECK (security_level > 0)
);

CREATE TABLE access_rights (
    role_id INT NOT NULL,
    room_id INT NOT NULL,
    access_level VARCHAR(50) NOT NULL,
    PRIMARY KEY (role_id, room_id),
    FOREIGN KEY (role_id) REFERENCES roles(role_id) ON DELETE CASCADE,
    FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE CASCADE
);

CREATE TABLE access_logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    card_id INT NOT NULL,
    room_id INT NOT NULL,
    event_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('granted', 'denied') NOT NULL,
    FOREIGN KEY (card_id) REFERENCES access_cards(card_id) ON DELETE CASCADE,
    FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE CASCADE
);

CREATE TABLE system_users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    login VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role_id INT NOT NULL,
    FOREIGN KEY (role_id) REFERENCES roles(role_id)
);

CREATE INDEX idx_log_time ON access_logs(event_time);
CREATE INDEX idx_card_number ON access_cards(card_number);

INSERT INTO departments (name) VALUES ('IT-отдел'), ('Бухгалтерия'), ('Дирекция');
INSERT INTO roles (role_name) VALUES ('admin'), ('security'), ('viewer');
INSERT INTO employees (full_name, department_id) VALUES ('Иванов И.И.', 1), ('Петров П.П.', 2), ('Сидоров С.С.', 3);
INSERT INTO access_cards (card_number, employee_id) VALUES ('RFID-001', 1), ('RFID-002', 2), ('RFID-003', 3);
INSERT INTO rooms (room_name, security_level) VALUES ('Офис open-space', 1), ('Серверная', 3), ('Кабинет директора', 2);
INSERT INTO access_rights (role_id, room_id, access_level) VALUES (1, 1, 'full'), (2, 2, 'read'), (3, 3, 'full');
INSERT INTO access_logs (card_id, room_id, status) VALUES (1, 1, 'granted'), (3, 2, 'denied'), (2, 1, 'granted');

SELECT e.full_name, r.room_name, a.event_time 
FROM access_logs a
JOIN access_cards c ON a.card_id = c.card_id
JOIN employees e ON c.employee_id = e.employee_id
JOIN rooms r ON a.room_id = r.room_id
WHERE a.status = 'denied' AND a.event_time >= NOW() - INTERVAL 1 DAY;

SELECT e.full_name, COUNT(a.log_id) AS total_entries
FROM employees e
JOIN access_cards c ON e.employee_id = c.employee_id
JOIN access_logs a ON c.card_id = a.card_id
WHERE a.status = 'granted'
GROUP BY e.employee_id
ORDER BY total_entries DESC;

CREATE VIEW server_room_access AS
SELECT e.full_name, a.event_time, a.status
FROM access_logs a
JOIN access_cards c ON a.card_id = c.card_id
JOIN employees e ON c.employee_id = e.employee_id
JOIN rooms r ON a.room_id = r.room_id
WHERE r.room_name = 'Серверная';
