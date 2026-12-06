CREATE DATABASE IF NOT EXISTS `event_management_system`;

USE `event_management_system`;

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


CREATE TABLE users(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `first_name` VARCHAR(30) NOT NULL,
    `last_name` VARCHAR(30) NOT NULL,
    `birthdate` DATE NOT NULL,
    `email` VARCHAR(30) NOT NULL UNIQUE,
    `phone_num` VARCHAR(20),
    `username` VARCHAR(30) NOT NULL UNIQUE,
    `password` VARCHAR(255) NOT NULL,
    `gender` CHAR(1),
    
    CONSTRAINT chk_gender CHECK (`gender` IN ('F', 'M', 'O')),
    CONSTRAINT chk_birthdate CHECK(`birthdate` > '1900-01-01')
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
    `cap` INT NOT NULL,
    
    CONSTRAINT chk_cap CHECK(cap > 0),
    CONSTRAINT fk_sectors_venue_id FOREIGN KEY(`venue_id`) REFERENCES `venues`(`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);


CREATE TABLE `seats`(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `sector_id` INT NOT NULL,
    `row_num` INT NOT NULL,
    `seat_num` INT NOT NULL,
    
    CONSTRAINT chk_row CHECK(`row_num` > 0),
    CONSTRAINT chk_seat CHECK(`seat_num` > 0),
    CONSTRAINT unique_seat UNIQUE(`sector_id`,`row_num`,`seat_num`),
    CONSTRAINT fk_seats_sector_id FOREIGN KEY(`sector_id`) REFERENCES `sectors`(`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);


CREATE TABLE orders(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `user_id` INT NOT NULL,
    `status` ENUM('pending', 'paid', 'cancelled', 'refunded') NOT NULL DEFAULT ('pending'),
	`created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `total` DECIMAL(10, 2) NOT NULL,
    
    CONSTRAINT chk_total CHECK(`total` > 0),
    CONSTRAINT fk_orders_user_id FOREIGN KEY(`user_id`) REFERENCES users(`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);


CREATE TABLE `event_types`(
    `id` CHAR(3) PRIMARY KEY,
    `name` VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE `events`(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `title` VARCHAR(50) NOT NULL,
    `descr` TEXT NOT NULL,
    `start_at` DATETIME NOT NULL,
    `end_at` DATETIME NOT NULL,
    `venue_id` INT NOT NULL,
    `org_id` INT NOT NULL,
    `type_id` CHAR(3) NOT NULL,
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
    
    CONSTRAINT pk_events_sponsors PRIMARY KEY (`event_id`, `sponsor_id`),
    CONSTRAINT chk_amount CHECK (`amount` > 0),

    CONSTRAINT fk_events_sponsors_event FOREIGN KEY(`event_id`) REFERENCES `events`(`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
    
    CONSTRAINT fk_sponsor_id FOREIGN KEY (`sponsor_id`) REFERENCES `sponsors`(`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);


CREATE TABLE `tickets`(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `event_id` INT NOT NULL,
    `seat_id` INT NOT NULL,
    `price` DECIMAL(10, 2) NOT NULL,
    
    CONSTRAINT unique_ticket UNIQUE(`event_id`,`seat_id`), 
    CONSTRAINT chk_price CHECK (`price` > 0),

    CONSTRAINT fk_event_id 	FOREIGN KEY (`event_id`) REFERENCES `events`(`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
    
    CONSTRAINT fk_seat_id FOREIGN KEY (`seat_id`) REFERENCES `seats`(`id`)
	ON DELETE CASCADE
    ON UPDATE CASCADE
);


CREATE TABLE `order_items`(
	`id` INT PRIMARY KEY AUTO_INCREMENT,
    `order_id` INT NOT NULL,
    `ticket_id` INT NOT NULL UNIQUE,

    CONSTRAINT fk_order_id FOREIGN KEY (`order_id`) REFERENCES `orders`(`id`)
	ON DELETE CASCADE
    ON UPDATE CASCADE,

    CONSTRAINT fk_ticket_id FOREIGN KEY (`ticket_id`) REFERENCES `tickets`(`id`)
	ON DELETE CASCADE
    ON UPDATE CASCADE   
);
