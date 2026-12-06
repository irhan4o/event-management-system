-- тестове за третата точка на Stage 5 и четвъртата на Stage 6
-- insert-ове, които са грешни и показват, че проверките ги хващат
USE Event_Management_System;


START TRANSACTION;

-- B1. Полът не е F/M/O. ОЧАКВАНО: ERROR 3819 — нарушено е ограничението chk_gender.
INSERT INTO users (first_name,last_name,birthdate,email,username,password,gender) VALUES ('A','B','1990-01-01','b1@t.bg','b1','x','X');

-- B2. Дублиран имейл. ОЧАКВАНО: ERROR 1062 — дублиран запис за ключа 'users.email'.
INSERT INTO users (first_name,last_name,birthdate,email,username,password,gender) VALUES ('A','B','1990-01-01','ivan.petrov@mail.bg','b2','x','M');

-- B3. Събитие, което завършва преди да е започнало. ОЧАКВАНО: ERROR 3819 — нарушено е ограничението chk_end.
INSERT INTO events (title,descr,start_at,end_at,venue_id,org_id,type_id,min_age) VALUES ('T','x','2028-01-01 10:00','2028-01-01 09:00',6,1,'CUL',0);

-- B4. Опит за продажба на вече продаден билет (билет 4). ОЧАКВАНО: ERROR 1062 — дублиран запис за ключа 'order_items.ticket_id'.
INSERT INTO order_items (order_id, ticket_id) VALUES (15, 4);

-- B5. Добавяне на билет към платена поръчка (поръчка 1). ОЧАКВАНО: ERROR "Cannot add tickets to an order that is not in pending status."
INSERT INTO order_items (order_id, ticket_id) VALUES (1, 14);

-- B6. Билет за място в друга зала. ОЧАКВАНО: ERROR "Selected seat does not belong to the venue hosting the event."
INSERT INTO tickets (event_id, seat_id, price) VALUES (1, 19, 10);

-- B7. Две събития по едно и също време в една зала. ОЧАКВАНО: ERROR "Another event is already scheduled."
INSERT INTO events (title,descr,start_at,end_at,venue_id,org_id,type_id,min_age) VALUES ('T','x','2027-02-18 10:00','2027-02-18 12:00',1,1,'COR',0);

-- B8. Непълнолетен опитва да купи билет за събитие с ограничение 18+ (събитие 7). ОЧАКВАНО: ERROR "User does not meet the minimum age requirement for this event."
INSERT INTO users (first_name,last_name,birthdate,email,username,password,gender) VALUES ('Minor','Test','2015-05-05','minor@t.bg','minor_demo','x','M');
INSERT INTO orders (user_id,total) SELECT id, 1.00 FROM users WHERE username = 'minor_demo';
INSERT INTO tickets (event_id,seat_id,price) VALUES (7, 6, 50.00);
INSERT INTO order_items (order_id, ticket_id)
SELECT o.id, t.id FROM orders o JOIN users u ON u.id = o.user_id, tickets t
WHERE u.username = 'minor_demo' AND t.event_id = 7 AND t.seat_id = 6;

ROLLBACK;

-- ---------- Ограничения ----------
-- C1. ОЧАКВАНО: chk_birthdate
START TRANSACTION;
INSERT INTO users (first_name, last_name, birthdate, email, username, password, gender)
VALUES ('A', 'B', '1899-01-01', 'c1@test.bg', 'c1_test', 'x', 'M');
ROLLBACK;

-- C2. ОЧАКВАНО: chk_cap
START TRANSACTION;
INSERT INTO sectors (venue_id, name, cap) VALUES (10, 'C2', 0);
ROLLBACK;

-- C3. ОЧАКВАНО: chk_row
START TRANSACTION;
INSERT INTO seats (sector_id, row_num, seat_num) VALUES (1, 0, 1);
ROLLBACK;

-- C4. ОЧАКВАНО: chk_seat
START TRANSACTION;
INSERT INTO seats (sector_id, row_num, seat_num) VALUES (1, 1, 0);
ROLLBACK;

-- C5. ОЧАКВАНО: chk_total
START TRANSACTION;
INSERT INTO orders (user_id, total) VALUES (5, 0);
ROLLBACK;

-- C6. ОЧАКВАНО: chk_min_age
START TRANSACTION;
INSERT INTO events (title, descr, start_at, end_at, venue_id, org_id, type_id, min_age)
VALUES ('C6', 'x', '2028-01-01 10:00', '2028-01-01 12:00', 6, 1, 'CUL', 100);
ROLLBACK;

-- C7. ОЧАКВАНО: chk_amount
START TRANSACTION;
INSERT INTO events_sponsors (event_id, sponsor_id, amount) VALUES (1, 3, 0);
ROLLBACK;

-- C8. ОЧАКВАНО: chk_price
START TRANSACTION;
INSERT INTO tickets (event_id, seat_id, price) VALUES (1, 4, 0);
ROLLBACK;

-- C9. Два еднакви номера на места в един сектор. ОЧАКВАНО: дублиран запис, unique_seat.
START TRANSACTION;
INSERT INTO seats (sector_id, row_num, seat_num) VALUES (1, 1, 1);
ROLLBACK;

-- C10. Два билета за едно място на едно събитие. ОЧАКВАНО: дублиран запис, unique_ticket.
START TRANSACTION;
INSERT INTO tickets (event_id, seat_id, price) VALUES (1, 1, 60);
ROLLBACK;

-- C11. Несъществуваща зала. ОЧАКВАНО: грешка за външен ключ.
START TRANSACTION;
INSERT INTO sectors (venue_id, name, cap) VALUES (999, 'C11', 10);
ROLLBACK;

-- ---------- Тригери ----------
-- T1. Премахване на билети от платена поръчка. ОЧАКВАНО: 'Cannot remove tickets from a finalized or cancelled order.'
START TRANSACTION;
DELETE FROM order_items WHERE order_id = 1;
ROLLBACK;

-- T2. Билет за събитие, което вече е започнало. ОЧАКВАНО: 'Cannot purchase a ticket for an event that has already started or ended.'
START TRANSACTION;
INSERT INTO events (title, descr, start_at, end_at, venue_id, org_id, type_id, min_age)
VALUES ('T2 past event', 'x', '2020-01-01 10:00', '2020-01-01 12:00', 1, 1, 'CUL', 0);
INSERT INTO tickets (event_id, seat_id, price) SELECT MAX(id), 1, 10 FROM events;
INSERT INTO order_items (order_id, ticket_id) SELECT 15, MAX(id) FROM tickets;
ROLLBACK;

-- T3. Преместване на билет на място в друга зала. ОЧАКВАНО: 'Selected seat does not belong to the venue hosting the event.'
START TRANSACTION;
UPDATE tickets SET seat_id = 24 WHERE id = 6;
ROLLBACK;

-- T4. Преместване на събитие 7 във времевия интервал на събитие 1. ОЧАКВАНО: 'Updated schedule overlaps with another event in the same venue.'
START TRANSACTION;
UPDATE events SET start_at = '2027-02-18 10:00', end_at = '2027-02-18 12:00' WHERE id = 7;
ROLLBACK;

-- T5. Добавяне на повече места от капацитета на сектора. ОЧАКВАНО: 'Maximum seat capacity for this sector has been reached.'
START TRANSACTION;
INSERT INTO sectors (venue_id, name, cap) VALUES (10, 'T5 tiny', 1);
INSERT INTO seats (sector_id, row_num, seat_num) SELECT MAX(id), 1, 1 FROM sectors;
INSERT INTO seats (sector_id, row_num, seat_num) SELECT MAX(id), 1, 2 FROM sectors;
ROLLBACK;