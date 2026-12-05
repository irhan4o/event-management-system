-- ===================== B. STATEMENTS THAT MUST BE REJECTED (constraints + triggers) =====================
-- Everything below runs inside one transaction that is rolled back at the end, so the data stays untouched.
-- Run: mysql --force -v ems_test < expected_rejection_tests.sql
-- --force lets the client continue after each expected error (in Workbench, turn off "stop on errors").
-- Note: ROLLBACK removes the rows, but used AUTO_INCREMENT ids are not given back.
START TRANSACTION;

-- B1. gender outside F/M/O.                       EXPECTED: ERROR 3819 Check constraint 'chk_gender' is violated.
INSERT INTO users (first_name,last_name,birthdate,email,username,password,gender) VALUES ('A','B','1990-01-01','b1@t.bg','b1','x','X');

-- B2. duplicate e-mail.                           EXPECTED: ERROR 1062 Duplicate entry ... for key 'users.email'
INSERT INTO users (first_name,last_name,birthdate,email,username,password,gender) VALUES ('A','B','1990-01-01','ivan.petrov@mail.bg','b2','x','M');

-- B3. event that ends before it starts.           EXPECTED: ERROR 3819 Check constraint 'chk_end' is violated.
INSERT INTO events (title,descr,start_at,end_at,venue_id,org_id,type_id,min_age) VALUES ('T','x','2028-01-01 10:00','2028-01-01 09:00',6,1,'CUL',0);

-- B4. selling an already sold ticket (ticket 4).  EXPECTED: ERROR 1062 Duplicate entry ... for key 'order_items.ticket_id'
INSERT INTO order_items (order_id, ticket_id) VALUES (15, 4);

-- B5. adding a ticket to a PAID order (order 1).  EXPECTED: ERROR "Cannot add tickets to an order that is not in pending status."
INSERT INTO order_items (order_id, ticket_id) VALUES (1, 14);

-- B6. ticket for a seat of another venue.         EXPECTED: ERROR "Selected seat does not belong to the venue hosting the event."
INSERT INTO tickets (event_id, seat_id, price) VALUES (1, 19, 10);

-- B7. two events at the same time in one venue.   EXPECTED: ERROR "Another event is already scheduled in this venue during the selected time."
INSERT INTO events (title,descr,start_at,end_at,venue_id,org_id,type_id,min_age) VALUES ('T','x','2027-02-18 10:00','2027-02-18 12:00',1,1,'COR',0);

-- B8. a child buys a ticket for an 18+ event (event 7).   EXPECTED: ERROR "User does not meet the minimum age requirement for this event."
INSERT INTO users (first_name,last_name,birthdate,email,username,password,gender) VALUES ('Minor','Test','2015-05-05','minor@t.bg','minor_demo','x','M');
INSERT INTO orders (user_id,total) SELECT id, 1.00 FROM users WHERE username = 'minor_demo';
INSERT INTO tickets (event_id,seat_id,price) VALUES (7, 6, 50.00);
INSERT INTO order_items (order_id, ticket_id)
SELECT o.id, t.id FROM orders o JOIN users u ON u.id = o.user_id, tickets t
WHERE u.username = 'minor_demo' AND t.event_id = 7 AND t.seat_id = 6;

ROLLBACK;

-- ---------- Constraints ----------
-- C1. EXPECTED: chk_birthdate
START TRANSACTION;
INSERT INTO users (first_name, last_name, birthdate, email, username, password, gender)
VALUES ('A', 'B', '1899-01-01', 'c1@test.bg', 'c1_test', 'x', 'M');
ROLLBACK;

-- C2. EXPECTED: chk_cap
START TRANSACTION;
INSERT INTO sectors (venue_id, name, cap) VALUES (10, 'C2', 0);
ROLLBACK;

-- C3. EXPECTED: chk_row
START TRANSACTION;
INSERT INTO seats (sector_id, row_num, seat_num) VALUES (1, 0, 1);
ROLLBACK;

-- C4. EXPECTED: chk_seat
START TRANSACTION;
INSERT INTO seats (sector_id, row_num, seat_num) VALUES (1, 1, 0);
ROLLBACK;

-- C5. EXPECTED: chk_total
START TRANSACTION;
INSERT INTO orders (user_id, total) VALUES (5, 0);
ROLLBACK;

-- C6. EXPECTED: chk_min_age
START TRANSACTION;
INSERT INTO events (title, descr, start_at, end_at, venue_id, org_id, type_id, min_age)
VALUES ('C6', 'x', '2028-01-01 10:00', '2028-01-01 12:00', 6, 1, 'CUL', 100);
ROLLBACK;

-- C7. EXPECTED: chk_amount
START TRANSACTION;
INSERT INTO events_sponsors (event_id, sponsor_id, amount) VALUES (1, 3, 0);
ROLLBACK;

-- C8. EXPECTED: chk_price
START TRANSACTION;
INSERT INTO tickets (event_id, seat_id, price) VALUES (1, 4, 0);
ROLLBACK;

-- C9. Same seat twice in a sector.  EXPECTED: duplicate, unique_seat
START TRANSACTION;
INSERT INTO seats (sector_id, row_num, seat_num) VALUES (1, 1, 1);
ROLLBACK;

-- C10. Two tickets for one seat and event.  EXPECTED: duplicate, unique_ticket
START TRANSACTION;
INSERT INTO tickets (event_id, seat_id, price) VALUES (1, 1, 60);
ROLLBACK;

-- C11. Venue that does not exist.  EXPECTED: foreign key error
START TRANSACTION;
INSERT INTO sectors (venue_id, name, cap) VALUES (999, 'C11', 10);
ROLLBACK;

-- ---------- Triggers ----------
-- T1. Remove tickets from a PAID order.  EXPECTED: 'Cannot remove tickets from a finalized or cancelled order.'
START TRANSACTION;
DELETE FROM order_items WHERE order_id = 1;
ROLLBACK;

-- T2. Ticket for a past event.  EXPECTED: 'Cannot purchase a ticket for an event that has already started or ended.'
START TRANSACTION;
INSERT INTO events (title, descr, start_at, end_at, venue_id, org_id, type_id, min_age)
VALUES ('T2 past event', 'x', '2020-01-01 10:00', '2020-01-01 12:00', 1, 1, 'CUL', 0);
INSERT INTO tickets (event_id, seat_id, price) SELECT MAX(id), 1, 10 FROM events;
INSERT INTO order_items (order_id, ticket_id) SELECT 15, MAX(id) FROM tickets;
ROLLBACK;

-- T3. Move a ticket to a seat of another venue.  EXPECTED: 'Selected seat does not belong to the venue hosting the event.'
START TRANSACTION;
UPDATE tickets SET seat_id = 24 WHERE id = 6;
ROLLBACK;

-- T4. Move event 7 onto the time of event 1.  EXPECTED: 'Updated schedule overlaps with another event in the same venue.'
START TRANSACTION;
UPDATE events SET start_at = '2027-02-18 10:00', end_at = '2027-02-18 12:00' WHERE id = 7;
ROLLBACK;

-- T5. More seats than the capacity.  EXPECTED: 'Maximum seat capacity for this sector has been reached.'
START TRANSACTION;
INSERT INTO sectors (venue_id, name, cap) VALUES (10, 'T5 tiny', 1);
INSERT INTO seats (sector_id, row_num, seat_num) SELECT MAX(id), 1, 1 FROM sectors;
INSERT INTO seats (sector_id, row_num, seat_num) SELECT MAX(id), 1, 2 FROM sectors;
ROLLBACK;
