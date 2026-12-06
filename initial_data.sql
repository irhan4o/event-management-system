-- Ред на изпълнение върху празна база: Database_tables_keys.sql, triggers.sql, indexes.sql, initial_data.sql
USE Event_Management_System;


INSERT INTO event_types
VALUES
('CUL','Cultural & Entertainment'),
('SPO','Sports & Recreation'),
('COR','Corporate & Business'),
('EDU','Educational & Academic'),
('OTH','Other');


INSERT INTO sponsors (name, email, phone_num)
VALUES
('Telerik Academy', 'info@telerik-academy.bg', '+359 2 8001 100'),
('Vivacom Bulgaria', 'sponsor@vivacom.bg', '+359 2 4001 000'),
('A1 Bulgaria', 'partners@a1.bg', '+359 899 100 100'),
('Yettel Bulgaria', 'events@yettel.bg', '+359 888 123 456'),
('Sofiyska Voda', 'csr@sofiyskavoda.bg', '+359 2 8122 122'),
('Lukoil Bulgaria', 'sponsorship@lukoil.bg', '+359 700 11 800'),
('Kaufland Bulgaria', 'community@kaufland.bg', '+359 700 10 800'),
('Billa Bulgaria', 'marketing@billa.bg', '+359 2 4003 000'),
('Eurohold Bulgaria', 'office@eurohold.bg', '+359 2 9651 000'),
('New Boston Group', 'hello@newboston.bg', '+359 2 9444 555'),
('Software Group', 'contact@softgroup.bg', '+359 2 9876 543'),
('ProCredit Bank', 'sponsor@procredit.bg', '+359 700 17 007'),
('Nestle Bulgaria', 'info@nestle.bg', '+359 2 9712 345'),
('Coca-Cola Hellenic', 'bulgaria@coca-cola.bg', '+359 2 8112 233'),
('Bulstrad Vienna Insurance Group', 'partners@bulstrad.bg', NULL);


INSERT INTO organisers (name, email, phone_num)
VALUES
('Ivan Petrov', 'ivan.petrov@events.bg', '+359 888 111 222'),
('Maria Georgieva', 'maria.georgieva@events.bg', '+359 887 222 333'),
('Georgi Dimitrov', 'georgi.dimitrov@events.bg', '+359 889 333 444'),
('Elena Stoyanova', 'elena.stoyanova@events.bg', '+359 878 444 555'),
('Nikolay Ivanov', 'nikolay.ivanov@events.bg', '+359 877 555 666'),
('Desislava Koleva', 'desislava.koleva@events.bg', '+359 898 666 777'),
('Stefan Todorov', 'stefan.todorov@events.bg', '+359 899 777 888'),
('Petya Hristova', 'petya.hristova@events.bg', '+359 886 888 999'),
('Dimitar Angelov', 'dimitar.angelov@events.bg', '+359 885 999 000'),
('Radostina Nikolova', 'radostina.nikolova@events.bg', '+359 884 123 456'),
('Vasil Marinov', 'vasil.marinov@events.bg', '+359 876 234 567'),
('Teodora Popova', 'teodora.popova@events.bg', '+359 879 345 678'),
('Kristian Vasilev', 'kristian.vasilev@events.bg', '+359 883 456 789'),
('Yana Atanasova', 'yana.atanasova@events.bg', '+359 882 567 890'),
('Boris Kirilov', 'boris.kirilov@events.bg', NULL);


INSERT INTO users (first_name, last_name, birthdate, email, phone_num, username, password, gender)
VALUES
('Ivan', 'Petrov', '1990-03-15', 'ivan.petrov@mail.bg', '+359 888 111 222', 'ivan_petrov', SHA2('Pass#001', 256), 'M'),
('Maria', 'Georgieva', '1995-07-22', 'maria.georgieva@mail.bg', '+359 887 222 333', 'maria_georgieva', SHA2('Pass#002', 256), 'F'),
('Georgi', 'Dimitrov', '1988-11-05', 'georgi.dimitrov@mail.bg', '+359 889 333 444', 'georgi_dimitrov', SHA2('Pass#003', 256), 'M'),
('Elena', 'Stoyanova', '1992-01-30', 'elena.stoyanova@mail.bg', '+359 878 444 555', 'elena_stoyanova', SHA2('Pass#004', 256), 'F'),
('Nikolay', 'Ivanov', '2000-09-12', 'nikolay.ivanov@mail.bg', '+359 877 555 666', 'nikolay_ivanov', SHA2('Pass#005', 256), 'M'),
('Desislava', 'Koleva', '1997-05-18', 'desislava.koleva@mail.bg', '+359 898 666 777', 'desislava_koleva', SHA2('Pass#006', 256), 'F'),
('Stefan', 'Todorov', '1985-12-01', 'stefan.todorov@mail.bg', '+359 899 777 888', 'stefan_todorov', SHA2('Pass#007', 256), 'M'),
('Petya', 'Hristova', '1993-04-27', 'petya.hristova@mail.bg', '+359 886 888 999', 'petya_hristova', SHA2('Pass#008', 256), 'F'),
('Dimitar', 'Angelov', '1991-08-09', 'dimitar.angelov@mail.bg', '+359 885 999 000', 'dimitar_angelov', SHA2('Pass#009', 256), 'M'),
('Radostina', 'Nikolova', '1999-02-14', 'radostina.nikolova@mail.bg', '+359 884 123 456', 'radostina_nikolova', SHA2('Pass#010', 256), 'F'),
('Vasil', 'Marinov', '1987-06-23', 'vasil.marinov@mail.bg', '+359 876 234 567', 'vasil_marinov', SHA2('Pass#011', 256), 'M'),
('Teodora', 'Popova', '2001-10-31', 'teodora.popova@mail.bg', '+359 879 345 678', 'teodora_popova', SHA2('Pass#012', 256), 'F'),
('Alex', 'Morgan', '1994-03-08', 'alex.morgan@mail.bg', '+359 883 456 789', 'alex_morgan', SHA2('Pass#013', 256), 'O'),
('Yana', 'Atanasova', '1996-12-19', 'yana.atanasova@mail.bg', NULL, 'yana_atanasova', SHA2('Pass#014', 256), 'F'),
('Boris', 'Kirilov', '1989-07-04', 'boris.kirilov@mail.bg', '+359 882 567 890', 'boris_kirilov', SHA2('Pass#015', 256), NULL);


INSERT INTO venues (name, city, address)
VALUES
('National Palace of Culture', 'Sofia', '1 Bulgaria Square'),
('Arena Sofia', 'Sofia', '1 Asen Yordanov Boulevard'),
('Sofia Live Club', 'Sofia', '5 Tsar Osvoboditel Boulevard'),
('Ancient Theatre of Plovdiv', 'Plovdiv', '14 Tsar Ivaylo Street'),
('Plovdiv Expo Center', 'Plovdiv', '37 Tsar Boris III Obedinitel Boulevard'),
('Varna Summer Theatre', 'Varna', '1 Primorski Boulevard'),
('Burgas Sea Casino Hall', 'Burgas', '2 Sea Garden Alley'),
('Ruse Opera House', 'Ruse', '2 Alexandrovska Street'),
('Stara Zagora Opera House', 'Stara Zagora', '1 General Gurko Street'),
('Kazanlak Cultural Center', 'Kazanlak', '3 Rose Valley Street');


INSERT INTO sectors (venue_id, name, cap)
VALUES
(1, 'Hall 1 - Orchestra', 1200),
(1, 'Hall 1 - Balcony', 800),
(1, 'VIP Lounge', 150),
(2, 'Floor A', 4000),
(2, 'Lower Tier', 6000),
(2, 'Upper Tier', 8000),
(2, 'VIP Box', 200),
(3, 'Standing Area', 800),
(3, 'Balcony', 250),
(4, 'Front Rows', 600),
(4, 'Middle Rows', 1200),
(4, 'Upper Rows', 1500),
(5, 'Hall A', 1500),
(5, 'Hall B', 1000),
(5, 'Outdoor Area', 2000),
(6, 'Parterre', 1500),
(6, 'Gallery', 2000),
(6, 'VIP Section', 100),
(7, 'Main Hall', 700),
(7, 'Terrace', 300),
(8, 'Stalls', 400),
(8, 'Dress Circle', 250),
(8, 'Boxes', 60),
(9, 'Stalls', 350),
(9, 'Balcony', 200),
(9, 'Boxes', 50),
(10, 'Main Hall', 300),
(10, 'Gallery', 100);


INSERT INTO seats (sector_id, row_num, seat_num)
VALUES
(1, 1, 1), (1, 1, 2), (1, 1, 3),
(1, 2, 1), (1, 2, 2), (1, 2, 3),
(2, 1, 1), (2, 1, 2), (2, 1, 3),
(2, 2, 1), (2, 2, 2), (2, 2, 3),
(3, 1, 1), (3, 1, 2), (3, 1, 3),
(3, 2, 1), (3, 2, 2), (3, 2, 3),
(4, 1, 1), (4, 1, 2), (4, 1, 3),
(4, 2, 1), (4, 2, 2), (4, 2, 3),
(5, 1, 1), (5, 1, 2), (5, 1, 3),
(5, 2, 1), (5, 2, 2), (5, 2, 3);


-- Всички поръчки влизат като 'pending', защото тригерът позволява добавяне на билети само в такива.
-- total = 0.01 е временна стойност (CHECK total > 0); реалната сума се записва в края на файла.
INSERT INTO orders (user_id, status, created_at, total)
VALUES
(1, 'pending', '2026-01-10 10:15:00', 0.01),
(2, 'pending', '2026-01-12 14:30:00', 0.01),
(3, 'pending', '2026-01-15 09:45:00', 0.01),
(4, 'pending', '2026-01-18 18:20:00', 0.01),
(5, 'pending', '2026-01-20 11:05:00', 0.01),
(6, 'pending', '2026-02-02 16:40:00', 0.01),
(7, 'pending', '2026-02-05 12:10:00', 0.01),
(8, 'pending', '2026-02-08 20:00:00', 0.01),
(9, 'pending', '2026-02-14 08:30:00', 0.01),
(10, 'pending', '2026-02-20 13:25:00', 0.01),
(11, 'pending', '2026-03-01 17:50:00', 0.01),
(12, 'pending', '2026-03-05 19:15:00', 0.01),
(13, 'pending', '2026-03-10 10:00:00', 0.01),
(14, 'pending', '2026-03-15 15:35:00', 0.01),
(1, 'pending', '2026-03-20 21:10:00', 0.01);


INSERT INTO events (title, descr, start_at, end_at, venue_id, org_id, type_id, min_age)
VALUES
('Sofia Tech Summit 2027', 'A one-day conference on software, AI and cloud technologies with speakers from across Europe.', '2027-02-18 09:00:00', '2027-02-18 18:00:00', 1, 1, 'COR', 16),
('Winter Rock Night', 'A big rock concert featuring the best Bulgarian bands.', '2027-02-27 20:00:00', '2027-02-27 23:30:00', 2, 2, 'CUL', 12),
('Jazz at Sofia Live', 'An intimate evening of live jazz in the heart of the city.', '2027-03-06 21:00:00', '2027-03-07 00:00:00', 3, 3, 'CUL', 18),
('Ruse Opera Evening: La Traviata', 'A classic opera performance by the Ruse Opera ensemble.', '2027-03-20 18:30:00', '2027-03-20 21:30:00', 8, 8, 'CUL', 10),
('Sofia Basketball Cup Final', 'The final match of the national basketball cup.', '2027-03-28 18:00:00', '2027-03-28 21:00:00', 2, 11, 'SPO', 6),
('Plovdiv Food Expo', 'A three-day exhibition of local food producers, chefs and tastings.', '2027-04-09 10:00:00', '2027-04-11 18:00:00', 5, 5, 'OTH', 0),
('Startup Pitch Day', 'Young startups present their ideas to investors and mentors.', '2027-04-15 10:00:00', '2027-04-15 17:00:00', 1, 12, 'COR', 18),
('Stara Zagora Opera Gala', 'A gala evening with famous arias and guest soloists.', '2027-04-24 19:00:00', '2027-04-24 22:00:00', 9, 9, 'CUL', 8),
('Modern Art Exhibition', 'Works by contemporary Bulgarian and international artists.', '2027-05-07 10:00:00', '2027-05-09 19:00:00', 5, 13, 'EDU', 0),
('Ancient Theatre Gala', 'A summer gala night of drama and music in the ancient amphitheatre.', '2027-05-15 19:30:00', '2027-05-15 22:00:00', 4, 4, 'CUL', 0),
('Rose Festival Concert', 'An open concert as part of the traditional Rose Festival.', '2027-06-05 17:00:00', '2027-06-05 22:00:00', 10, 10, 'CUL', 0),
('Burgas Comedy Night', 'A stand-up comedy show with the most popular comedians.', '2027-06-12 20:00:00', '2027-06-12 22:30:00', 7, 7, 'CUL', 16),
('Varna Summer Music Fest', 'A three-day seaside music festival with local and foreign artists.', '2027-07-16 18:00:00', '2027-07-18 23:00:00', 6, 6, 'CUL', 14),
('The Little Prince', 'A family theatre play based on the famous story.', '2027-09-12 11:00:00', '2027-09-12 13:00:00', 4, 14, 'EDU', 4),
('Electronic Night Sofia', 'An all-night electronic music party with top DJs.', '2027-10-02 22:00:00', '2027-10-03 04:00:00', 3, 15, 'CUL', 18);


INSERT INTO events_sponsors (event_id, sponsor_id, amount)
VALUES
(1, 1, 15000.00),
(1, 2, 10000.00),
(1, 12, 5000.00),
(2, 3, 8000.00),
(2, 4, 6000.00),
(3, 5, 2500.00),
(4, 9, 3000.00),
(4, 13, 2000.00),
(5, 6, 12000.00),
(5, 7, 7500.00),
(6, 7, 9000.00),
(6, 8, 6500.00),
(6, 14, 4000.00),
(7, 1, 7000.00),
(7, 12, 4500.00),
(8, 9, 3500.00),
(9, 10, 2000.00),
(10, 15, 3000.00),
(11, 5, 4000.00),
(11, 14, 5500.00),
(12, 4, 2800.00),
(13, 2, 11000.00),
(13, 3, 9500.00),
(14, 13, 1500.00),
(15, 11, 3200.00);


INSERT INTO tickets (event_id, seat_id, price)
VALUES
-- Event 1: Sofia Tech Summit 2027 (venue 1)
(1, 1, 60.00),
(1, 2, 60.00),
(1, 3, 60.00),
(1, 7, 40.00),
(1, 8, 40.00),
(1, 13, 120.00),
-- Event 7: Startup Pitch Day (venue 1)
(7, 4, 45.00),
(7, 5, 45.00),
(7, 9, 30.00),
(7, 10, 30.00),
(7, 15, 90.00),
-- Event 2: Winter Rock Night (venue 2)
(2, 19, 80.00),
(2, 20, 80.00),
(2, 21, 80.00),
(2, 25, 60.00),
(2, 26, 60.00),
(2, 27, 60.00),
-- Event 5: Sofia Basketball Cup Final (venue 2)
(5, 22, 50.00),
(5, 23, 50.00),
(5, 28, 35.00),
(5, 29, 35.00),
(5, 30, 35.00),
-- Event 1: one more ticket (ticket id 23)
(1, 6, 60.00);


INSERT INTO order_items (order_id, ticket_id)
VALUES
(1, 4), (1, 8),
(2, 14),
(3, 1),
(4, 6), (4, 13), (4, 5),
(5, 7),
(6, 15),
(7, 11),
(8, 16),
(9, 17),
(10, 18), (10, 12),
(11, 20), (11, 21),
(12, 19),
(13, 23),
(14, 2), (14, 3), (14, 10),
(15, 9), (15, 22);


-- Тригерът е добавил цените към временната стойност, затова total се преизчислява от билетите
UPDATE orders
SET total = (
    SELECT SUM(t.price)
    FROM order_items oi
    JOIN tickets t ON t.id = oi.ticket_id
    WHERE oi.order_id = orders.id
)
WHERE id > 0;


-- Крайни статуси (поръчки 3, 9 и 15 остават 'pending')
UPDATE orders SET status = 'paid' WHERE id IN (1, 2, 4, 6, 8, 10, 12, 13);
UPDATE orders SET status = 'cancelled' WHERE id IN (5, 11);
UPDATE orders SET status = 'refunded' WHERE id IN (7, 14);
