USE Event_Management_System;

DELIMITER //




-- извличане на предстоящи събития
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






-- извличане на събития по тип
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






-- търсене на събития по име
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






-- извличане на най-продаваните събития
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






-- справка за приходите от събитие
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





-- извличане на историята на покупките на потребител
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
    INNER JOIN `sectors` `sec` ON `se`.`sector_id` = `sec`.`id`
    WHERE `o`.`user_id` = p_user_id
    ORDER BY `o`.`created_at` DESC, `o`.`id`, `t`.`id`;

END //

DELIMITER ;