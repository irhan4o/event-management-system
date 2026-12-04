USE event_management_system;

-- Accelerates event date-range queries and venue overlap validation
CREATE INDEX idx_events_venue_dates ON events(venue_id, start_at, end_at);
CREATE INDEX idx_events_dates ON events(start_at, end_at);

-- Accelerates searching events by title
CREATE INDEX idx_events_title ON events(title);

-- Accelerates filtering venues by city
CREATE INDEX idx_venues_city ON venues(city);

-- Accelerates reporting and filtering orders by status and creation date
CREATE INDEX idx_orders_status_date ON orders(status, created_at);

-- Accelerates filtering and sorting tickets by price for a specific event
CREATE INDEX idx_tickets_event_price ON tickets(event_id, price);

-- Accelerates searching users by last and first name
CREATE INDEX idx_users_fullname ON users(last_name, first_name);
