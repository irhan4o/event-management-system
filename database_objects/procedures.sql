-- Create event
DELIMITER //

CREATE PROCEDURE usp_create_event(
    IN p_title VARCHAR(50),
    IN p_descr TEXT,
    IN p_start_at DATETIME,
    IN p_end_at DATETIME,
    IN p_venue_id INT,
    IN p_org_id INT,
    IN p_type_id CHAR(3),
    IN p_min_age TINYINT
)
BEGIN
    IF p_title IS NULL OR TRIM(p_title) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Event title cannot be empty';
    END IF;

    IF p_descr IS NULL OR TRIM(p_descr) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Event description cannot be empty';
    END IF;

    IF p_start_at IS NULL OR p_end_at IS NULL
       OR p_end_at <= p_start_at THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid event dates';
    END IF;

    IF p_venue_id IS NULL OR NOT EXISTS (
        SELECT 1 FROM `venues` WHERE `id` = p_venue_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Venue does not exist';
    END IF;

    IF p_org_id IS NULL OR NOT EXISTS (
        SELECT 1 FROM `organisers` WHERE `id` = p_org_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Organiser does not exist';
    END IF;

    IF p_type_id IS NULL OR NOT EXISTS (
        SELECT 1 FROM `event_types` WHERE `id` = p_type_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Event type does not exist';
    END IF;

    IF p_min_age IS NULL OR p_min_age NOT BETWEEN 0 AND 99 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Minimum age must be between 0 and 99';
    END IF;

    INSERT INTO `events`(
        `title`, `descr`, `start_at`, `end_at`,
        `venue_id`, `org_id`, `type_id`, `min_age`
    )
    VALUES(
        p_title, p_descr, p_start_at, p_end_at,
        p_venue_id, p_org_id, p_type_id, p_min_age
    );
END //

DELIMITER ;

--  Get upcoming events
DELIMITER //

CREATE PROCEDURE usp_get_upcoming_events()
BEGIN
    SELECT
        `e`.`id`,
        `e`.`title`,
        `e`.`descr`,
        `e`.`start_at`,
        `e`.`end_at`,
        `et`.`name` AS 'event_type',
        `o`.`name` AS 'organiser',
        `v`.`name` AS 'venue',
        `v`.`city`,
        `e`.`min_age`
    FROM `events` `e`
    INNER JOIN `event_types` `et` ON `e`.`type_id` = `et`.`id`
    INNER JOIN `organisers` `o` ON `e`.`org_id` = `o`.`id`
    INNER JOIN `venues` `v` ON `e`.`venue_id` = `v`.`id`
    WHERE `e`.`start_at` > NOW()
    ORDER BY `e`.`start_at` ASC;
END //

DELIMITER ;

-- Get events by type
DELIMITER //

CREATE PROCEDURE usp_get_events_by_type(IN p_type_id CHAR(3))
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM `event_types` WHERE `id` = p_type_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Event type does not exist';
    END IF;

    SELECT
        `e`.`id`,
        `e`.`title`,
        `e`.`descr`,
        `e`.`start_at`,
        `e`.`end_at`,
        `et`.`name` AS 'event_type',
        `o`.`name` AS 'organiser',
        `v`.`name` AS 'venue',
        `v`.`city`,
        `e`.`min_age`
    FROM `events` `e`
    INNER JOIN `event_types` `et` ON `e`.`type_id` = `et`.`id`
    INNER JOIN `organisers` `o` ON `e`.`org_id` = `o`.`id`
    INNER JOIN `venues` `v` ON `e`.`venue_id` = `v`.`id`
    WHERE `e`.`type_id` = `p_type_id`
    ORDER BY `e`.`start_at`;
END //

DELIMITER ;

-- Search event by name
DELIMITER //

CREATE PROCEDURE usp_search_events(
    IN p_title VARCHAR(50)
)
BEGIN
    IF p_title IS NULL OR TRIM(p_title) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Search title cannot be empty';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM events
        WHERE title LIKE CONCAT('%', TRIM(p_title), '%')
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No events found';
    END IF;

    SELECT
        `e`.`id`,
        `e`.`title`,
        `e`.`descr`,
        `e`.`start_at`,
        `e`.`end_at`,
        `et`.`name` AS 'event_type',
        `o`.`name` AS 'organiser',
        `v`.`name` AS 'venue',
        `v`.`city`,
        `e`.`min_age`
    FROM `events` `e`
    INNER JOIN `event_types` `et` ON `e`.`type_id` = `et`.`id`
    INNER JOIN `organisers` `o` ON `e`.`org_id` = `o`.`id`
    INNER JOIN `venues` `v` ON `e`.`venue_id` = `v`.`id`
    WHERE `e`.`title` LIKE CONCAT('%', TRIM(p_title), '%')
    ORDER BY `e`.`start_at` ASC;

END //

DELIMITER ;

-- Get bestselling events
DELIMITER //

CREATE PROCEDURE usp_get_best_selling_events(
    IN p_limit INT
)
BEGIN
    IF p_limit IS NULL OR p_limit <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Limit must be greater than 0';
    END IF;

    SELECT
        `e`.`id` AS 'event_id',
        `e`.`title`,
        `et`.`name` AS 'event_type',
        `v`.`name` AS 'venue',
        `v`.`city`,
        COUNT(`oi`.`id`) AS 'sold_tickets',
        COALESCE(SUM(`t`.`price`), 0) AS 'total_revenue'
    FROM `events` `e`
    INNER JOIN `event_types` `et` ON `e`.`type_id` = `et`.`id`
    INNER JOIN `venues` `v` ON `e`.`venue_id` = `v`.`id`
    INNER JOIN `tickets` `t` ON `e`.`id` = `t`.`event_id`
    INNER JOIN `order_items` `oi` ON `t`.`id` = `oi`.`ticket_id`
    INNER JOIN `orders` `o` ON `oi`.`order_id` = `o`.`id`
    WHERE `o`.`status` = 'paid'
    GROUP BY
        `e`.`id`,
        `e`.`title`,
        `et`.`name`,
        `v`.`name`,
        `v`.`city`
    ORDER BY `sold_tickets` DESC
    LIMIT p_limit;

END //

DELIMITER ;

-- Get event revenue
DELIMITER //

CREATE PROCEDURE usp_get_event_revenue(
    IN p_event_id INT
)
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM events
        WHERE `id` = p_event_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Event does not exist';
    END IF;

    SELECT
        `e`.`id` AS `event_id`,
        `e`.`title`,
        COUNT(`o`.`id`) AS 'sold_tickets',
        SUM(
            CASE
                WHEN `o`.`id` IS NOT NULL THEN `t`.`price`
                ELSE 0
            END
        ) AS 'total_revenue'
    FROM `events` `e`
    LEFT JOIN `tickets` `t` ON `e`.`id` = `t`.`event_id`
    LEFT JOIN `order_items` `oi` ON `t`.`id` = `oi`.`ticket_id`
    LEFT JOIN `orders` `o` ON `oi`.`order_id` = `o`.`id`
        AND `o`.`status` = 'paid'
    WHERE `e`.`id` = p_event_id
    GROUP BY `e`.`id`, `e`.`title`;

END //

DELIMITER ;

-- Get user purchase history
DELIMITER //

CREATE PROCEDURE usp_get_user_purchase_history(
    IN p_user_id INT
)
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM `users`
        WHERE `id` = p_user_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'User does not exist';
    END IF;

    SELECT
        `o`.`id` AS 'order_id',
        `o`.`created_at`,
        `o`.`status`,
        `o`.`total`,
        `e`.`title` AS 'event_title',
        `e`.`start_at`,
        `t`.`id` AS 'ticket_id',
        `t`.`price` AS 'ticket_price',
        `sec`.`name` AS 'sector',
        `se`.`row_num`,
        `se`.`seat_num`
    FROM `orders` `o`
    INNER JOIN `order_items` `oi` ON `o`.`id` = `oi`.`order_id`
    INNER JOIN `tickets` `t` ON `oi`.`ticket_id` = `t`.`id`
    INNER JOIN `events` `e` ON `t`.`event_id` = `e`.`id`
    INNER JOIN `seats` `se` ON `t`.`seat_id` = `se`.`id`
    INNER JOIN `sectors sec` ON `se`.`sector_id` = `sec`.`id`
    WHERE `o`.`user_id` = p_user_id
    ORDER BY `o`.`created_at` DESC, `o`.`id`, `t`.`id`;

END //

DELIMITER ;
