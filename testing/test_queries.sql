USE Event_Management_System;


-- предстоящи събития в София от 1 март 2027 г., подредени по начална дата
SELECT e.id, e.title, e.start_at, v.name AS venue, o.name AS organiser
FROM events e
JOIN venues v ON v.id = e.venue_id
JOIN organisers o ON o.id = e.org_id
WHERE v.city = 'Sofia' AND e.start_at >= '2027-03-01'
ORDER BY e.start_at;


-- брой предложени, заети и свободни билети за всяко събитие
SELECT e.id, e.title,
       COUNT(t.id) AS offered,
       COUNT(oi.id) AS taken,
       COUNT(t.id) - COUNT(oi.id) AS free_tickets
FROM events e
JOIN tickets t ON t.event_id = e.id
LEFT JOIN order_items oi ON oi.ticket_id = t.id
GROUP BY e.id, e.title
ORDER BY e.id;


-- събития със спонсорски суми над средната сума за събитие
SELECT e.id, e.title, SUM(es.amount) AS sponsor_money
FROM events e
JOIN events_sponsors es ON es.event_id = e.id
GROUP BY e.id, e.title
HAVING SUM(es.amount) > (SELECT SUM(amount) / COUNT(DISTINCT event_id) FROM events_sponsors)
ORDER BY sponsor_money DESC, e.id;


-- петте спонсора с най-голяма обща сума на спонсорствата
SELECT RANK() OVER (ORDER BY SUM(es.amount) DESC) AS place, s.id, s.name, SUM(es.amount) AS total_amount
FROM sponsors s
JOIN events_sponsors es ON es.sponsor_id = s.id
GROUP BY s.id, s.name
ORDER BY place, s.id
LIMIT 5;


-- брой събития по тип, включително типовете без събития
SELECT et.id, et.name, COUNT(e.id) AS events
FROM event_types et
LEFT JOIN events e ON e.type_id = et.id
GROUP BY et.id, et.name
ORDER BY et.id;


-- месечни приходи от платени поръчки и натрупана обща сума
SELECT EXTRACT(YEAR FROM created_at) AS order_year, EXTRACT(MONTH FROM created_at) AS order_month,
       SUM(total) AS revenue,
       SUM(SUM(total)) OVER (ORDER BY EXTRACT(YEAR FROM created_at), EXTRACT(MONTH FROM created_at)) AS running_total
FROM orders
WHERE status = 'paid'
GROUP BY EXTRACT(YEAR FROM created_at), EXTRACT(MONTH FROM created_at)
ORDER BY order_year, order_month;


-- потребители без билети, добавени към поръчки
SELECT u.id, u.username
FROM users u
WHERE NOT EXISTS (SELECT 1 FROM orders o JOIN order_items oi ON oi.order_id = o.id WHERE o.user_id = u.id)
ORDER BY u.id;
