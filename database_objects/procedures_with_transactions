USE Event_Management_System;


DELIMITER //


-- Процедура за добавяне на билет към поръчка използваща транзакция в себе си
CREATE PROCEDURE add_ticket_to_order(
    IN p_order_id INT,
    IN p_ticket_id INT
)
BEGIN
    DECLARE v_status VARCHAR(20) DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT status INTO v_status
    FROM orders
    WHERE id = p_order_id
    FOR UPDATE;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Order not found';
    END IF;

    IF v_status <> 'pending' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Order is not pending';
    END IF;

    INSERT INTO order_items (order_id, ticket_id)
    VALUES (p_order_id, p_ticket_id);

    COMMIT;
END//



DELIMITER ;