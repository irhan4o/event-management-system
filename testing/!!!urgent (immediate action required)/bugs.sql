-- ===================== C. BUGS FOUND (these statements SHOULD fail / be correct, but are not) =====================

-- !!!!!!!!!!!!!НУЖДНИ СА ПРОМЕНИ ПО БД СТРУКТУРАТА

START TRANSACTION;

-- C1. BUG-03: an order with ONE 50.00 ticket must total 50.00.   ACTUAL: 50.01

INSERT INTO tickets (event_id, seat_id, price) VALUES (5, 19, 50.00);
SET @new_ticket = LAST_INSERT_ID();
INSERT INTO orders (user_id, total) VALUES (5, 0.01);
SET @new_order = LAST_INSERT_ID();
INSERT INTO order_items (order_id, ticket_id) VALUES (@new_order, @new_ticket);

SELECT id, total FROM orders ORDER BY id DESC LIMIT 1;   -- total = 50.01

-- C2. BUG-05: a PAID order must not be re-opened.   ACTUAL: it works (1 row affected) and the status is 'pending' again
UPDATE orders SET status = 'pending' WHERE id = 1;
SELECT id, status FROM orders WHERE id = 1;

ROLLBACK;

