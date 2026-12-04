USE Event_Management_System;
DELIMITER //

-- 1. UNIFIED VALIDATION WHEN ADDING A TICKET TO AN ORDER
-- Validates: order status is 'pending', event has not started, and user meets min_age.
CREATE TRIGGER trg_validate_order_item_insert
BEFORE INSERT ON order_items
FOR EACH ROW
BEGIN
    DECLARE user_bdate DATE;
    DECLARE ord_status VARCHAR(20);
    DECLARE event_start DATETIME;
    DECLARE req_age TINYINT;

    SELECT o.status, u.birthdate INTO ord_status, user_bdate
    FROM orders o
    JOIN users u ON o.user_id = u.id
    WHERE o.id = NEW.order_id;

    IF ord_status != 'pending' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot add tickets to an order that is not in pending status.';
    END IF;

    SELECT e.start_at, e.min_age INTO event_start, req_age
    FROM tickets t
    JOIN events e ON t.event_id = e.id
    WHERE t.id = NEW.ticket_id;

    IF event_start <= NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot purchase a ticket for an event that has already started or ended.';
    END IF;

    IF TIMESTAMPDIFF(YEAR, user_bdate, event_start) < req_age THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'User does not meet the minimum age requirement for this event.';
    END IF;
END//


-- 2. PREVENT REMOVING TICKETS FROM FINALIZED ORDERS
-- Blocks deletion of order items if the order is no longer in 'pending' status.
CREATE TRIGGER trg_lock_finalized_order_delete
BEFORE DELETE ON order_items
FOR EACH ROW
BEGIN
    DECLARE ord_status VARCHAR(20);

    SELECT status INTO ord_status FROM orders WHERE id = OLD.order_id;

    IF ord_status != 'pending' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot remove tickets from a finalized or cancelled order.';
    END IF;
END//


-- 3. AUTOMATICALLY RECALCULATE ORDER TOTAL ON INSERT
-- Adds the ticket price to orders.total when a new item is inserted.
CREATE TRIGGER trg_update_order_total_insert
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    DECLARE ticket_price DECIMAL(10, 2);

    SELECT price INTO ticket_price FROM tickets WHERE id = NEW.ticket_id;

    UPDATE orders
    SET total = total + ticket_price
    WHERE id = NEW.order_id;
END//


-- 4. AUTOMATICALLY RECALCULATE ORDER TOTAL ON DELETE
-- Subtracts the ticket price from orders.total when an item is removed.
CREATE TRIGGER trg_update_order_total_delete
AFTER DELETE ON order_items
FOR EACH ROW
BEGIN
    DECLARE ticket_price DECIMAL(10, 2);

    SELECT price INTO ticket_price FROM tickets WHERE id = OLD.ticket_id;

    UPDATE orders
    SET total = GREATEST(0, total - ticket_price)
    WHERE id = OLD.order_id;
END//


-- 5. VALIDATE TICKET VENUE AND SEAT MATCH (INSERT & UPDATE)
-- Ensures the assigned seat belongs to the venue hosting the event.
CREATE TRIGGER trg_validate_ticket_venue_insert
BEFORE INSERT ON tickets
FOR EACH ROW
BEGIN
    DECLARE event_venue INT;
    DECLARE seat_venue INT;

    SELECT venue_id INTO event_venue FROM events WHERE id = NEW.event_id;
    
    SELECT s.venue_id INTO seat_venue 
    FROM seats st
    JOIN sectors s ON st.sector_id = s.id
    WHERE st.id = NEW.seat_id;

    IF event_venue != seat_venue THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Selected seat does not belong to the venue hosting the event.';
    END IF;
END//

CREATE TRIGGER trg_validate_ticket_venue_update
BEFORE UPDATE ON tickets
FOR EACH ROW
BEGIN
    DECLARE event_venue INT;
    DECLARE seat_venue INT;

    IF NEW.event_id != OLD.event_id OR NEW.seat_id != OLD.seat_id THEN
        SELECT venue_id INTO event_venue FROM events WHERE id = NEW.event_id;
        
        SELECT s.venue_id INTO seat_venue 
        FROM seats st
        JOIN sectors s ON st.sector_id = s.id
        WHERE st.id = NEW.seat_id;

        IF event_venue != seat_venue THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Selected seat does not belong to the venue hosting the event.';
        END IF;
    END IF;
END//


-- 6. PREVENT OVERLAPPING EVENTS IN THE SAME VENUE (INSERT & UPDATE)
-- Ensures no two events are scheduled in the same venue during overlapping time slots.
CREATE TRIGGER trg_prevent_event_overlap_insert
BEFORE INSERT ON events
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1 FROM events
        WHERE venue_id = NEW.venue_id
          AND (NEW.start_at < end_at AND NEW.end_at > start_at)
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Another event is already scheduled in this venue during the selected time.';
    END IF;
END//

CREATE TRIGGER trg_prevent_event_overlap_update
BEFORE UPDATE ON events
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1 FROM events
        WHERE venue_id = NEW.venue_id
          AND id != NEW.id
          AND (NEW.start_at < end_at AND NEW.end_at > start_at)
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Updated schedule overlaps with another event in the same venue.';
    END IF;
END//


-- 7. ENFORCE SECTOR CAPACITY LIMIT
-- Ensures the total number of created seats in a sector does not exceed sectors.cap.
CREATE TRIGGER trg_check_sector_capacity
BEFORE INSERT ON seats
FOR EACH ROW
BEGIN
    DECLARE current_seats INT;
    DECLARE max_cap INT;

    SELECT COUNT(*) INTO current_seats FROM seats WHERE sector_id = NEW.sector_id;
    SELECT cap INTO max_cap FROM sectors WHERE id = NEW.sector_id;

    IF current_seats >= max_cap THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Maximum seat capacity for this sector has been reached.';
    END IF;
END//

DELIMITER ;
