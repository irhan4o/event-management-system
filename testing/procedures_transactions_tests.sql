-- STAGE 6 point 5 - Procedures and transactions (MySQL, on valid_data)
-- Run: mysql --force -t -v ems_valid < procedures_transactions.sql        Use a test copy of the database.
-- --force continues after each expected error (in Workbench, turn off "stop on errors").
-- Errors marked EXPECTED are the PASS result.

-- P1. EXPECTED: 15 rows (until 18.02.2027)
CALL usp_get_upcoming_events();

-- P2. EXPECTED: 9 rows;  then 'Event type does not exist'
CALL usp_get_events_by_type('CUL');
CALL usp_get_events_by_type('XXX');

-- P3. EXPECTED: events 1, 3, 5, 15;  'Search title cannot be empty';  'No events found'
CALL usp_search_events('sofia');
CALL usp_search_events('   ');
CALL usp_search_events('zzz');

-- P4. EXPECTED (sold / revenue): event 2: 5 / 360.00, event 1: 4 / 260.00, event 5: 2 / 100.00, event 7: 1 / 45.00
CALL usp_get_best_selling_events(5);

-- P5. EXPECTED: event 1: 4 / 260.00;  event 6 (no tickets): 0 / 0.00
CALL usp_get_event_revenue(1);
CALL usp_get_event_revenue(6);

-- P6. EXPECTED: 4 rows, order 15 (tickets 9, 22) before order 1 (tickets 4, 8)
CALL usp_get_user_purchase_history(1);

-- P7. EXPECTED: 'Limit must be greater than 0', 'Event does not exist', 'User does not exist'
CALL usp_get_best_selling_events(0);
CALL usp_get_event_revenue(999);
CALL usp_get_user_purchase_history(999);

-- ---------- Transaction procedure ----------
-- add_ticket_to_order commits by itself, so do NOT wrap it in a transaction.
-- All tickets in valid_data are sold, so P8 creates a free one (id 900) and the last line removes it.
-- Note: after id 900, new tickets are numbered from 901, even once it is deleted.

-- P8. Successful purchase.  EXPECTED: total 115.00 (65 + 50)
INSERT INTO tickets (id, event_id, seat_id, price) VALUES (900, 5, 19, 50.00);
CALL add_ticket_to_order(15, 900);
SELECT total FROM orders WHERE id = 15;

-- P9. EXPECTED: duplicate on ticket_id;  'Order is not pending';  'Order not found';  foreign key error
CALL add_ticket_to_order(15, 4);
CALL add_ticket_to_order(1, 4);
CALL add_ticket_to_order(999, 4);
CALL add_ticket_to_order(15, 999);

-- P10. The failed calls saved nothing.  EXPECTED: total 115.00, items 3
SELECT o.total, COUNT(oi.id) AS items
FROM orders o JOIN order_items oi ON oi.order_id = o.id
WHERE o.id = 15
GROUP BY o.total;

-- P11. Clean-up, also tests the delete trigger.  EXPECTED: total back to 65.00
DELETE FROM order_items WHERE order_id = 15 AND ticket_id = 900;
SELECT total FROM orders WHERE id = 15;

-- ---------- Plain transaction with SAVEPOINT (uses the free ticket 900) ----------
-- TX1. EXPECTED: duplicate error;  items = 3;  after ROLLBACK items = 2
START TRANSACTION;
INSERT INTO order_items (order_id, ticket_id) VALUES (15, 900);
SAVEPOINT before_second;
INSERT INTO order_items (order_id, ticket_id) VALUES (15, 4);
ROLLBACK TO SAVEPOINT before_second;
SELECT COUNT(*) AS items FROM order_items WHERE order_id = 15;
ROLLBACK;
SELECT COUNT(*) AS items FROM order_items WHERE order_id = 15;

DELETE FROM tickets WHERE id = 900;
