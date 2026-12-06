USE Event_Management_System;



-- P1. ОЧАКВАНО: 15 реда (до 18.02.2027 г.)
CALL usp_get_upcoming_events();

-- P2. ОЧАКВАНО: 9 реда; след това грешка 'Event type does not exist'
CALL usp_get_events_by_type('CUL');
CALL usp_get_events_by_type('SPA');

-- P3. ОЧАКВАНО: събития 1, 3, 5, 15; грешки 'Search title cannot be empty' и 'No events found'
CALL usp_search_events('sofia');
CALL usp_search_events('   ');
CALL usp_search_events('zzz');

-- P4. ОЧАКВАНО: продадени билети / приходи — събитие 2: 5 / 360.00, събитие 1: 4 / 260.00, събитие 5: 2 / 100.00, събитие 7: 1 / 45.00
CALL usp_get_best_selling_events(5);

-- P5. ОЧАКВАНО: събитие 1: 4 / 260.00; събитие 6 (без билети): 0 / 0.00
CALL usp_get_event_revenue(1);
CALL usp_get_event_revenue(6);

-- P6. ОЧАКВАНО: 4 реда; поръчка 15 (билети 9, 22) преди поръчка 1 (билети 4, 8)
CALL usp_get_user_purchase_history(1);

-- P7. ОЧАКВАНО: грешки 'Limit must be greater than 0', 'Event does not exist' и 'User does not exist'
CALL usp_get_best_selling_events(0);
CALL usp_get_event_revenue(999);
CALL usp_get_user_purchase_history(999);

-- ---------- Процедура за транзакция ----------

-- P8. Успешна покупка. ОЧАКВАНО: обща сума 115.00 (65 + 50)
INSERT INTO tickets (id, event_id, seat_id, price) VALUES (900, 5, 19, 50.00);
CALL add_ticket_to_order(15, 900);
SELECT total FROM orders WHERE id = 15;

-- P9. ОЧАКВАНО: грешка за дублиран ticket_id; 'Order is not pending'; 'Order not found'; грешка за външен ключ
CALL add_ticket_to_order(15, 4);
CALL add_ticket_to_order(1, 4);
CALL add_ticket_to_order(999, 4);
CALL add_ticket_to_order(15, 999);

-- P10. Неуспешните извиквания не са записали промени. ОЧАКВАНО: обща сума 115.00, 3 елемента
SELECT o.total, COUNT(oi.id) AS items
FROM orders o JOIN order_items oi ON oi.order_id = o.id
WHERE o.id = 15
GROUP BY o.total;

-- P11. Почистване, което проверява и тригера при изтриване. ОЧАКВАНО: общата сума се връща на 65.00
DELETE FROM order_items WHERE order_id = 15 AND ticket_id = 900;
SELECT total FROM orders WHERE id = 15;

-- ---------- Обикновена транзакция със SAVEPOINT (използва свободния билет 900) ----------
-- TX1. ОЧАКВАНО: грешка за дублиран билет; преди ROLLBACK броят е 3, след ROLLBACK — 2
START TRANSACTION;
INSERT INTO order_items (order_id, ticket_id) VALUES (15, 900);
SAVEPOINT before_second;
INSERT INTO order_items (order_id, ticket_id) VALUES (15, 4);
ROLLBACK TO SAVEPOINT before_second;
SELECT COUNT(*) AS items FROM order_items WHERE order_id = 15;
ROLLBACK;
SELECT COUNT(*) AS items FROM order_items WHERE order_id = 15;

DELETE FROM tickets WHERE id = 900;