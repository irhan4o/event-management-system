-- ===================== A. PRODUCTION SCENARIOS (queries from Stage 1) =====================
-- A1. Upcoming events in Sofia after 1 March 2027 (JOIN + filter).   EXPECTED: events 3, 5, 7, 15
SELECT e.id, e.title, e.start_at, v.name AS venue, o.name AS organiser
FROM events e JOIN venues v ON v.id = e.venue_id JOIN organisers o ON o.id = e.org_id
WHERE v.city = 'Sofia' AND e.start_at >= '2027-03-01'
ORDER BY e.start_at;


-- A2. Sponsor ranking (window function RANK, with a tie).
--     EXPECTED: rank 1 sponsor 1 (22000.00), 2 -> sponsor 2 (21000.00), 3 -> sponsor 3 (17500.00); sponsors 12 and 14 tie on 9500.00 (both rank 6)
-- V1
SELECT RANK() OVER (ORDER BY SUM(es.amount) DESC) AS rnk, s.id, s.name, SUM(es.amount) AS total_amount
FROM sponsors s JOIN events_sponsors es ON es.sponsor_id = s.id
GROUP BY s.id, s.name ORDER BY rnk, s.id LIMIT 8;

-- V2
SELECT s.id, s.name, SUM(es.amount) AS total_amount
FROM sponsors s JOIN events_sponsors es ON es.sponsor_id = s.id
GROUP BY s.id, s.name ORDER BY SUM(es.amount) DESC, s.id ASC LIMIT 8;

-- A3. Booked hours per venue (date arithmetic).   EXPECTED: venue 5 -> 2 events / 113.0 h, venue 6 -> 1 / 53.0 h, venue 1 -> 2 / 16.0 h
SELECT v.id, v.name, COUNT(e.id) AS events, ROUND(SUM(TIMESTAMPDIFF(SECOND, e.start_at, e.end_at)) / 3600, 1) AS booked_hours
FROM venues v LEFT JOIN events e ON e.venue_id = v.id
GROUP BY v.id, v.name ORDER BY booked_hours DESC LIMIT 3;

-- A4. Events per type, including types with no events (LEFT JOIN).   EXPECTED: COR 2, CUL 9, EDU 2, OTH 1, SPO 1
SELECT et.id, COUNT(e.id) AS events
FROM event_types et LEFT JOIN events e ON e.type_id = et.id
GROUP BY et.id ORDER BY et.id;
