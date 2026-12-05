-- В този файл заявките връщат неправилни резултати при БД, заредена с initial_data.sql.
-- За правилни резултати трябва БД да се изпразни и да се изпълни valid_data_mysql.sql

-- D1. Row counts. EXPECTED: event_types 5, events 15, events_sponsors 25, order_items 4, orders 15,
--     organisers 15, seats 30, sectors 28, sponsors 15, tickets 22, users 15, venues 10
SELECT 'event_types' AS table_name, COUNT(*) AS total FROM event_types
UNION ALL SELECT 'events', COUNT(*) FROM events
UNION ALL SELECT 'events_sponsors', COUNT(*) FROM events_sponsors
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'organisers', COUNT(*) FROM organisers
UNION ALL SELECT 'seats', COUNT(*) FROM seats
UNION ALL SELECT 'sectors', COUNT(*) FROM sectors
UNION ALL SELECT 'sponsors', COUNT(*) FROM sponsors
UNION ALL SELECT 'tickets', COUNT(*) FROM tickets
UNION ALL SELECT 'users', COUNT(*) FROM users
UNION ALL SELECT 'venues', COUNT(*) FROM venues;

-- D2. Stored order total must equal the sum of its ticket prices.
-- SHOULD: 0 rows.   TODAY (BUG): order 3 stores 60.00 but its tickets cost 100.00
SELECT o.id, o.total, SUM(t.price) AS ticket_sum
FROM orders o
JOIN order_items oi ON oi.order_id = o.id
JOIN tickets t ON t.id = oi.ticket_id
GROUP BY o.id, o.total
HAVING o.total <> SUM(t.price);

-- D3. A paid order must contain tickets.
-- SHOULD: 0 rows.   TODAY (BUG): 8 rows (orders 1, 2, 4, 6, 8, 10, 12, 13)
SELECT o.id, o.status, o.total
FROM orders o
LEFT JOIN order_items oi ON oi.order_id = o.id
WHERE o.status = 'paid' AND oi.id IS NULL
ORDER BY o.id;

-- D4. Ticket seat must be in the event's venue. EXPECTED: 0 rows
SELECT t.id AS ticket_id
FROM tickets t
JOIN events e ON e.id = t.event_id
JOIN seats st ON st.id = t.seat_id
JOIN sectors sc ON sc.id = st.sector_id
WHERE sc.venue_id <> e.venue_id;

-- D5. No two events overlap in one venue. EXPECTED: 0 rows
SELECT a.id AS event_a, b.id AS event_b
FROM events a
JOIN events b ON a.venue_id = b.venue_id AND a.id < b.id
             AND a.start_at < b.end_at AND a.end_at > b.start_at;

-- D6. No sector holds more seats than its capacity. EXPECTED: 0 rows
SELECT sc.id, sc.cap, COUNT(st.id) AS seats
FROM sectors sc
JOIN seats st ON st.sector_id = sc.id
GROUP BY sc.id, sc.cap
HAVING COUNT(st.id) > sc.cap;

-- D7. Passwords are stored as 64-character hashes, not plain text. EXPECTED: 15
SELECT COUNT(*) AS hashed_passwords FROM users WHERE CHAR_LENGTH(password) = 64;

-- D8. How complete is the test data? TODAY: events_without_tickets 11, venues_without_seats 8
SELECT
  (SELECT COUNT(*) FROM events e WHERE NOT EXISTS (SELECT 1 FROM tickets t WHERE t.event_id = e.id)) AS events_without_tickets,
  (SELECT COUNT(*) FROM venues v WHERE NOT EXISTS (
       SELECT 1 FROM sectors sc JOIN seats st ON st.sector_id = sc.id WHERE sc.venue_id = v.id)) AS venues_without_seats;
