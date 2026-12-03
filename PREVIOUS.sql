CREATE DATABASE `demo2`;
USE `demo2`;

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

CREATE TABLE `users`(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `first_name` VARCHAR(30) NOT NULL,
    `last_name` VARCHAR(30) NOT NULL,
    `birthdate` DATE NOT NULL,
    `email` VARCHAR(30) NOT NULL UNIQUE,
    `phone_num` VARCHAR(20),
    `username` VARCHAR(30) NOT NULL UNIQUE,
    `password` VARCHAR(255) NOT NULL,
    `gender` CHAR(1),
    `address` VARCHAR(50),
    
    CONSTRAINT chk_gender CHECK (`gender` IN ('F', 'M', 'O')),
    CONSTRAINT chk_birthdate CHECK(`birthdate` > '1900-01-01')
); 

CREATE TABLE `orders`(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `order_num` VARCHAR(20) NOT NULL UNIQUE,
    `user_id` INT NOT NULL,
    `status` ENUM('pending', 'paid', 'cancelled', 'refunded') NOT NULL 
		DEFAULT ('pending'),
	`created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `delivery_type` ENUM('Courier', 'Online') NOT NULL, 
    `delivery_address` VARCHAR(50) NOT NULL,
    `total` DECIMAL(10, 2) NOT NULL,
    
    CONSTRAINT chk_total CHECK(`total` > 0)
);

DELIMITER //
CREATE TRIGGER before_order_insert
BEFORE INSERT ON `orders`
FOR EACH ROW
BEGIN
    IF NEW.delivery_type = 'Courier' THEN
        SET NEW.total = NEW.total + 5.00;
    END IF;
END //
DELIMITER ;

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
    `dist` INT, 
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
    `type` ENUM('Cultural & Entertainment', 'Sports & Recreation', 'Corporate & Business', 'Educational & Academic') NOT NULL,
    `min_age` TINYINT NOT NULL,
    
    CONSTRAINT chk_end CHECK(`end_at` > `start_at`),
    CONSTRAINT chk_min_age CHECK(`min_age` BETWEEN 0 AND 99),
    
    CONSTRAINT fk_venue_id FOREIGN KEY(`venue_id`) REFERENCES `venues`(`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
    
    CONSTRAINT fk_org_id FOREIGN KEY(`org_id`) REFERENCES `organisers`(`id`)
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
    CONSTRAINT chk_price CHECK(`price` >= 0) 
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