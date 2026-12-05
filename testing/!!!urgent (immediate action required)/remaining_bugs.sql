-- Defects NOT covered by bugs.sql (MySQL, on valid_data)
-- Run: mysql --force -t -v ems_valid < remaining_bugs.sql
-- Each block ends with ROLLBACK. SHOULD = correct behaviour, TODAY = what happens now.

-- C3. The last ticket of a pending order cannot be removed.
-- SHOULD: both deletes work, total 0.   TODAY: second delete fails on chk_total
START TRANSACTION;
DELETE FROM order_items WHERE order_id = 15 AND ticket_id = 9;
DELETE FROM order_items WHERE order_id = 15 AND ticket_id = 22;
ROLLBACK;

-- C4. UPDATE on order_items skips all order checks.
-- SHOULD: error.   TODAY: ticket 9 lands in paid order 1, totals stay 85.00 and 65.00
START TRANSACTION;
UPDATE order_items SET order_id = 1 WHERE ticket_id = 9;
SELECT o.id, o.status, o.total, oi.ticket_id
FROM orders o JOIN order_items oi ON oi.order_id = o.id
WHERE o.id IN (1, 15) ORDER BY o.id, oi.ticket_id;
ROLLBACK;

-- C5. Ticket 7 belongs to cancelled order 5 and cannot be sold again.
-- SHOULD: the insert works.   TODAY: duplicate error on ticket_id
START TRANSACTION;
INSERT INTO order_items (order_id, ticket_id) VALUES (15, 7);
ROLLBACK;

-- C6. Deleting a ticket that is in an order breaks the order total.
-- SHOULD: total 35.00.
-- TODAY: the delete works, total stays 65.00 (cascades do not fire triggers).
START TRANSACTION;
DELETE FROM tickets WHERE id = 9;
SELECT total FROM orders WHERE id = 15;
ROLLBACK;

-- C7. A seat can be MOVED into a full sector.
-- SHOULD: error.   TODAY: the sector with capacity 1 holds 2 seats
START TRANSACTION;
INSERT INTO sectors (venue_id, name, cap) VALUES (1, 'C7 tiny', 1);
INSERT INTO seats (sector_id, row_num, seat_num) SELECT MAX(id), 9, 9 FROM sectors;
UPDATE seats SET sector_id = (SELECT MAX(id) FROM sectors) WHERE id = 6;
SELECT COUNT(*) AS seats_in_sector FROM seats WHERE sector_id = (SELECT MAX(id) FROM sectors);
ROLLBACK;

-- C8. An event can change venue after its tickets exist.
-- SHOULD: error.   TODAY: 5 tickets point to seats in the wrong venue
START TRANSACTION;
UPDATE events SET venue_id = 6 WHERE id = 5;
SELECT COUNT(*) AS wrong_tickets
FROM tickets t
JOIN events e ON e.id = t.event_id
JOIN seats st ON st.id = t.seat_id
JOIN sectors sc ON sc.id = st.sector_id
WHERE e.id = 5 AND sc.venue_id <> e.venue_id;
ROLLBACK;

-- C9. % is not treated as text in the title search.
-- SHOULD: 'No events found'.   TODAY: all 15 events
CALL usp_search_events('%');
