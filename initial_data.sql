-- първо да се създаде базата Database_tables_keys.sql
-- да се добавят някакви примерни данни в базата, аз добавям само за новата таблица event_types
USE Event_Management_System;

INSERT INTO event_types
VALUES
('CUL','Cultural & Entertainment'),
('SPO','Sports & Recreation'),
('COR','Corporate & Business'),
('EDU','Educational & Academic'),
('OTH','Other');