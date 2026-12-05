-- STAGE 6.3 - Production scenarios, different query types (MySQL)
-- Run: mysql -t -v ems_test < valid_queries.sql    Read-only, run on the seed data.

-- S1. A visitor looks for events in Sofia from 1 March 2027.   (JOIN + filter)
-- EXPECTED: events 3, 5, 7, 15 in date order
SELECT e.id, e.title, e.start_at, v.name AS venue, o.name AS organiser
FROM events e
JOIN venues v ON v.id = e.venue_id
JOIN organisers o ON o.id = e.org_id
WHERE v.city = 'Sofia' AND e.start_at >= '2027-03-01'
ORDER BY e.start_at;

-- S2. An organiser checks ticket availability per event.   (LEFT JOIN + GROUP BY)
-- EXPECTED (offered/taken/free): event 1: 6/2/4, event 2: 6/0/6, event 5: 5/1/4, event 7: 5/1/4
SELECT e.id, e.title,
       COUNT(t.id) AS offered,
       COUNT(oi.id) AS taken,
       COUNT(t.id) - COUNT(oi.id) AS free_tickets
FROM events e
JOIN tickets t ON t.event_id = e.id
LEFT JOIN order_items oi ON oi.ticket_id = t.id
GROUP BY e.id, e.title
ORDER BY e.id;

-- S3. Which events raised more sponsor money than the average event?   (HAVING + subquery)
-- EXPECTED: events 1 (30000), 13 (20500), 5 (19500), 6 (19500), 2 (14000), 7 (11500)
SELECT e.id, e.title, SUM(es.amount) AS sponsor_money
FROM events e
JOIN events_sponsors es ON es.event_id = e.id
GROUP BY e.id, e.title
HAVING SUM(es.amount) > (SELECT SUM(amount) / COUNT(DISTINCT event_id) FROM events_sponsors)
ORDER BY sponsor_money DESC, e.id;

-- S4. Top 5 sponsors.   (window function RANK)
-- EXPECTED: sponsors 1 (22000), 2 (21000), 3 (17500), 7 (16500), 6 (12000)
SELECT RANK() OVER (ORDER BY SUM(es.amount) DESC) AS place, s.id, s.name, SUM(es.amount) AS total_amount
FROM sponsors s
JOIN events_sponsors es ON es.sponsor_id = s.id
GROUP BY s.id, s.name
ORDER BY place, s.id
LIMIT 5;

-- S5. Events per type, including types with none.   (LEFT JOIN)
-- EXPECTED: COR 2, CUL 9, EDU 2, OTH 1, SPO 1
SELECT et.id, et.name, COUNT(e.id) AS events
FROM event_types et
LEFT JOIN events e ON e.type_id = et.id
GROUP BY et.id, et.name
ORDER BY et.id;

-- S6. Monthly paid revenue with a running total.   (GROUP BY + window)
-- EXPECTED: 2026-1: 445.50 / 445.50, 2026-2: 615.75 / 1061.25, 2026-3: 300.50 / 1361.75
-- Note: these come from orders.total; D3 shows the paid orders have no tickets yet.
SELECT EXTRACT(YEAR FROM created_at) AS order_year, EXTRACT(MONTH FROM created_at) AS order_month,
       SUM(total) AS revenue,
       SUM(SUM(total)) OVER (ORDER BY EXTRACT(YEAR FROM created_at), EXTRACT(MONTH FROM created_at)) AS running_total
FROM orders
WHERE status = 'paid'
GROUP BY EXTRACT(YEAR FROM created_at), EXTRACT(MONTH FROM created_at)
ORDER BY order_year, order_month;

-- S7. Customers with no ticket in any order, e.g. for a marketing campaign.   (NOT EXISTS)
-- EXPECTED: 13 users (only users 1 and 3 have tickets in an order)
SELECT u.id, u.username
FROM users u
WHERE NOT EXISTS (SELECT 1 FROM orders o JOIN order_items oi ON oi.order_id = o.id WHERE o.user_id = u.id)
ORDER BY u.id;
