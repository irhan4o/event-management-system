CREATE DATABASE `demo1`;
USE `demo1`;

CREATE TABLE `sponsors`(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `name` VARCHAR(50) NOT NULL,
    `email` VARCHAR(30) NOT NULL UNIQUE,
    `phone_num` VARCHAR(20)
);

CREATE TABLE `organisers`(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `name` VARCHAR(50) NOT NULL,
    `email` VARCHAR(30) NOT NULL UNIQUE,
    `phone_num` VARCHAR(20)
);

CREATE TABLE `event_types`(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `name` VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE `users`(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `first_name` VARCHAR(30) NOT NULL,
    `last_name` VARCHAR(30) NOT NULL,
    `birthdate` DATE NOT NULL,
    `email` VARCHAR(30) NOT NULL UNIQUE,
    `phone_num` VARCHAR(20),
    `username` VARCHAR(30) NOT NULL UNIQUE,
    `password` VARCHAR(15) NOT NULL, -- ?
    `gender` CHAR(1),
    `address` VARCHAR(50),
    
    CONSTRAINT chk_gender CHECK (`gender` IN ('F', 'M', 'O')),
    CONSTRAINT chk_birthdate CHECK(`birthdate` > '1900-01-01')
); 

CREATE TABLE `delivery_methods`(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `name` VARCHAR(15) NOT NULL UNIQUE,
    `fee` DECIMAL(10, 2) NOT NULL,
    
    CONSTRAINT chk_fee CHECK(`fee` >= 0)
);

CREATE TABLE `orders`(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `order_num` VARCHAR(20) NOT NULL UNIQUE,
    `user_id` INT NOT NULL,
    `status` ENUM('pending', 'paid', 'cancelled', 'refunded') NOT NULL 
		DEFAULT ('pending'),
	`created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `delivery_type_id` INT NOT NULL, -- delivery_type?
    `delivery_address` VARCHAR(50) NOT NULL,
    -- без delivery_fee
    `total` DECIMAL(10, 2) NOT NULL,
    
    CONSTRAINT chk_total CHECK(`total` > 0),
    CONSTRAINT fk_delivery_type_id FOREIGN KEY(`delivery_type_id`) REFERENCES `delivery_methods`(`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

CREATE TABLE `venues`(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `name` VARCHAR(40) NOT NULL,
    `city` VARCHAR(30) NOT NULL,
    `address` VARCHAR(50) NOT NULL
);

CREATE TABLE `sectors`(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `venue_id` INT NOT NULL,
    `name` VARCHAR(50) NOT NULL,
    `dist` INT, -- какво е?
    `cap` INT,
    
    CONSTRAINT chk_dist CHECK(`dist` >= 0),
    CONSTRAINT chk_cap CHECK(`cap` > 0)
);

CREATE TABLE `seats`(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `sector_id` INT NOT NULL,
    `row_num` INT NOT NULL,
    `seat_num` INT NOT NULL,
    
    CONSTRAINT chk_row CHECK(`row_num` > 0),
    CONSTRAINT chk_seat CHECK(`seat_num` > 0)
);

CREATE TABLE `events`(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `title` VARCHAR(50) NOT NULL,
    `descr` TEXT NOT NULL,
    `start_at` DATETIME NOT NULL,
    `end_at` DATETIME NOT NULL,
    `venue_id` INT NOT NULL,
    `org_id` INT NOT NULL,
    `type_id` INT NOT NULL,
    `min_age` TINYINT NOT NULL,
    
    CONSTRAINT chk_end CHECK(`end_at` > `start_at`),
    CONSTRAINT chk_min_age CHECK(`min_age` BETWEEN 0 AND 99),
    
    CONSTRAINT fk_venue_id FOREIGN KEY(`venue_id`) REFERENCES `venues`(`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
    
    CONSTRAINT fk_org_id FOREIGN KEY(`org_id`) REFERENCES `organisers`(`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
    
    CONSTRAINT fk_type_id FOREIGN KEY(`type_id`) REFERENCES `event_types`(`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

CREATE TABLE `events_sponsors`(
	`event_id` INT NOT NULL,
    `sponsor_id` INT NOT NULL,
    `amount` DECIMAL(10, 2) NOT NULL,
    
    CONSTRAINT PRIMARY KEY (`event_id`, `sponsor_id`),
    FOREIGN KEY fk_event_id (`event_id`) REFERENCES `events`(`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
    
    FOREIGN KEY fk_sponsor_id (`sponsor_id`) REFERENCES `sponsors`(`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

CREATE TABLE `ticket_types`(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `event_id` INT NOT NULL,
    `name` VARCHAR(20) NOT NULL,
    `color` CHAR(7) NOT NULL,
    `price` DECIMAL(10, 2) NOT NULL,
    
    CONSTRAINT fk_event_id2 FOREIGN KEY(`event_id`) REFERENCES `events`(`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
    
    CONSTRAINT chk_color CHECK(`color` LIKE '#______'),
    CONSTRAINT chk_price CHECK(`price` >= 0) -- > или >=?
);

CREATE TABLE `tickets`(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `event_id` INT NOT NULL,
    `type_id` INT NOT NULL,
    `sector_id` INT NOT NULL,
    `seat_id` INT NOT NULL,
    
    CONSTRAINT fk_event_id 	FOREIGN KEY (`event_id`) REFERENCES `events`(`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
    
    CONSTRAINT fk_type_id1 	FOREIGN KEY (`type_id`) REFERENCES `ticket_types`(`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
    
    CONSTRAINT fk_sector_id FOREIGN KEY (`sector_id`) REFERENCES `sectors`(`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
    
    CONSTRAINT fk_seat_id FOREIGN KEY (`seat_id`) REFERENCES `seats`(`id`)
	ON DELETE CASCADE
    ON UPDATE CASCADE
);

CREATE TABLE `order_items`(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `order_id` INT NOT NULL,
    `ticket_id` INT NOT NULL,
    `price` DECIMAL(10, 2) NOT NULL,
    
    CONSTRAINT check_price CHECK(`price` >= 0)
);


-- Select your database first
-- USE your_database_name;

SET FOREIGN_KEY_CHECKS = 0;

-- 1. ORGANISERS
INSERT INTO organisers (id, name, email, phone_num) VALUES
(1, 'John Smith', 'john@events.com', '+359888111222'),
(2, 'Maria Ivanova', 'maria@events.com', '+359888333444'),
(3, 'Peter Brown', 'peter@events.com', '+359888555666');

-- 2. EVENT_TYPES
INSERT INTO event_types (id, name) VALUES
(1, 'Concert'),
(2, 'Conference'),
(3, 'Festival');

-- 3. VENUES
INSERT INTO venues (id, name, city, address) VALUES
(1, 'National Palace of Culture', 'Sofia', '1 Bulgaria Square'),
(2, 'Arena Sofia', 'Sofia', '1 Asen Yordanov Street');

-- 4. SPONSORS
INSERT INTO sponsors (id, name, email, phone_num) VALUES
(1, 'Coca Cola', 'contact@cocacola.com', '+359888111000'),
(2, 'Samsung', 'contact@samsung.com', '+359888222000'),
(3, 'A1 Bulgaria', 'office@a1.bg', '+359888333000');

-- 5. USERS
INSERT INTO users
(id, first_name, last_name, birthdate, email, phone_num,
 username, password, gender, address) VALUES
(1, 'Ivan', 'Petrov', '1998-05-12', 'ivan@gmail.com',
 '+359888123456', 'ivan98', 'dummy_hash_1', 'M', 'Sofia, Bulgaria'),

(2, 'Anna', 'Georgieva', '2000-08-20', 'anna@gmail.com',
 '+359888234567', 'anna2000', 'dummy_hash_2', 'F', 'Plovdiv, Bulgaria'),

(3, 'Georgi', 'Dimitrov', '1995-02-15', 'georgi@gmail.com',
 '+359888345678', 'georgi95', 'dummy_hash_3', 'M', 'Varna, Bulgaria'),

(4, 'Elena', 'Ivanova', '2001-11-03', 'elena@gmail.com',
 '+359888456789', 'elena01', 'dummy_hash_4', 'F', 'Sofia, Bulgaria');

-- 6. DELIVERY_METHODS
INSERT INTO delivery_methods (id, name, fee) VALUES
(1, 'Email', 0.00),
(2, 'Courier', 5.00),
(3, 'Express Courier', 10.00);

-- 7. EVENTS
INSERT INTO events
(id, title, descr, start_at, end_at, venue_id, org_id, type_id, min_age)
VALUES
(1, 'Summer Music Concert',
 'A live music concert featuring popular artists.',
 '2026-12-15 18:00:00', '2026-12-15 23:00:00',
 1, 1, 1, 16),

(2, 'Technology Conference 2026',
 'A conference about modern technology and innovation.',
 '2026-12-20 09:00:00', '2026-12-20 18:00:00',
 1, 2, 2, 18),

(3, 'Sofia Music Festival',
 'A three-day festival with international performers.',
 '2026-12-25 12:00:00', '2026-12-25 23:00:00',
 2, 3, 3, 18);

-- 8. SECTORS
INSERT INTO sectors (id, venue_id, name, dist, cap) VALUES
(1, 1, 'VIP Section', 10, 100),
(2, 1, 'Regular Section', 20, 300),
(3, 2, 'Front Stage', 5, 150),
(4, 2, 'General Admission', 15, 500);

-- 9. SEATS
INSERT INTO seats (id, sector_id, row_num, seat_num) VALUES
(1, 1, 1, 1),
(2, 1, 1, 2),
(3, 2, 2, 1),
(4, 2, 2, 2),
(5, 3, 1, 1),
(6, 3, 1, 2),
(7, 4, 2, 1),
(8, 4, 2, 2);

-- 10. TICKET_TYPES
INSERT INTO ticket_types (id, event_id, name, color, price) VALUES
(1, 1, 'VIP', '#FFD700', 150.00),
(2, 1, 'Standard', '#00AAFF', 60.00),
(3, 2, 'Premium', '#FF0000', 120.00),
(4, 2, 'Regular', '#00FF00', 50.00),
(5, 3, 'Front Stage', '#FF00FF', 200.00),
(6, 3, 'General', '#FFFFFF', 80.00);

-- 11. EVENTS_SPONSORS
INSERT INTO events_sponsors (event_id, sponsor_id, amount) VALUES
(1, 1, 5000.00),
(1, 2, 3000.00),
(2, 2, 7000.00),
(2, 3, 2500.00),
(3, 1, 6000.00),
(3, 3, 4000.00);

-- 12. TICKETS
INSERT INTO tickets (id, event_id, type_id, sector_id, seat_id) VALUES
(1, 1, 1, 1, 1),
(2, 1, 2, 1, 2),
(3, 2, 3, 2, 3),
(4, 2, 4, 2, 4),
(5, 3, 5, 3, 5),
(6, 3, 6, 3, 6);

-- 13. ORDERS
INSERT INTO orders
(id, order_num, user_id, status, created_at,
 delivery_type_id, delivery_address, total) VALUES
(1, 'ORD-2026-001', 1, 'paid', '2026-11-01 10:30:00',
 1, 'ivan@gmail.com', 210.00),

(2, 'ORD-2026-002', 2, 'paid', '2026-11-02 14:15:00',
 2, 'Plovdiv, Bulgaria', 175.00),

(3, 'ORD-2026-003', 3, 'pending', '2026-11-03 16:45:00',
 1, 'georgi@gmail.com', 280.00);

-- 14. ORDER_ITEMS
INSERT INTO order_items (id, order_id, ticket_id, price) VALUES
(1, 1, 1, 150.00),
(2, 1, 2, 60.00),
(3, 2, 3, 120.00),
(4, 2, 4, 50.00),
(5, 3, 5, 200.00),
(6, 3, 6, 80.00);


