USE Event_Management_System;


CREATE INDEX idx_events_venue_dates ON `events`(venue_id, start_at, end_at); -- търсене на събития по място и дати
CREATE INDEX idx_events_dates ON `events`(start_at, end_at); -- търсене на събития по начална и крайна дата
CREATE INDEX idx_events_title ON `events`(title); -- търсене на събитие по име (title)
CREATE INDEX idx_venues_city ON venues(city); -- търсене на места по град
CREATE INDEX idx_orders_status_date ON orders(`status`, created_at); -- филтриране на поръчки по статус и дата на създаване
CREATE INDEX idx_tickets_event_price ON tickets(event_id, price); -- търсене и сортиране на билети по цена за конкретно събитие
CREATE INDEX idx_users_fullname ON users(last_name, first_name); -- търсене на потребители по фамилия и собствено име
