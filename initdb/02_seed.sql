-- Sample data for development
-- All accounts use the password Demo1234! (stored as a bcrypt hash)
-- The database is empty at this point, so all IDs start at 1.

INSERT INTO tenants (name)
VALUES ('Raumwerk North'),
       ('Raumwerk West');

-- 1 to 6: Raumwerk North, 7 to 9: Raumwerk West
INSERT INTO users (tenant_id, email, password_hash, first_name, last_name, phone, role)
SELECT tenant_id, email, '$2b$10$/QpuvDWsnAUxVzsGW2Ijpu31WUlwnNTw7acjIPQ7/Yz8ziRUtoMFK', first_name, last_name, phone, role
FROM (VALUES (1, 'client@example.com', 'Mia', 'Leitner', '+43 000 1001', 'CLIENT'),
             (1, 'client2@example.com', 'Jonas', 'Wolf', NULL, 'CLIENT'),
             (1, 'manager@example.com', 'Noah', 'Berger', '+43 000 1003', 'MANAGER'),
             (1, 'owner@example.com', 'Lea', 'Hofer', '+43 000 1004', 'SERVICE_OWNER'),
             (1, 'owner2@example.com', 'Sara', 'Maier', NULL, 'SERVICE_OWNER'),
             (1, 'accountant@example.com', 'Elias', 'Bauer', NULL, 'ACCOUNTANT'),
             (2, 'client.west@example.com', 'Anna', 'Kern', NULL, 'CLIENT'),
             (2, 'manager.west@example.com', 'Paul', 'Fuchs', NULL, 'MANAGER'),
             (2, 'owner.west@example.com', 'Nina', 'Huber', NULL, 'SERVICE_OWNER'))
         AS seed (tenant_id, email, first_name, last_name, phone, role);

INSERT INTO categories (tenant_id, name, sort_order)
VALUES (1, 'Rooms and Equipment', 1),
       (1, 'IT and Network', 2),
       (1, 'Reception and Supplies', 3),
       (2, 'IT and Network', 1);

INSERT INTO services (tenant_id, category_id, name, description, terms, price, sla, area,
                      is_available, is_visible, sort_order)
VALUES (1, 1, 'Meeting Room Equipment', 'Help with screens, audio and video calls.',
        'Please state the room and time.', 0, '2 hours', 'Meeting rooms', TRUE, TRUE, 1),
       (1, 1, 'Room Setup', 'Rearrange tables and chairs for an event.',
        'Request at least two business days in advance.', 45, '2 business days', 'Meeting rooms', TRUE, TRUE, 2),
       (1, 2, 'Printing Service', 'Help with printing and scanning.',
        'Please state the floor.', 0, '1 business day', 'Workspaces', TRUE, TRUE, 1),
       (1, 2, 'Wi-Fi Support', 'Help with Wi-Fi problems.',
        'Please state the affected device.', 0, '4 hours', 'Workspaces', TRUE, TRUE, 2),
       (1, 3, 'Monitor Rental', 'Additional screen for one working day.',
        'Pick up at reception, price per day.', 8, '1 business day', 'Reception', TRUE, TRUE, 1),
       (1, 3, 'Parcel Service', 'Parcels are accepted at reception.',
        'Currently not available.', 3.50, '1 business day', 'Reception', FALSE, TRUE, 2),
       (2, 4, 'Wi-Fi Support', 'Help with Wi-Fi problems.',
        'Please state the affected device.', 0, '4 hours', 'Workspaces', TRUE, TRUE, 1);

-- Each of the six statuses appears at least once
INSERT INTO tickets (tenant_id, service_id, client_id, created_by, owner_id, title, description, status,
                     priority, resolution_summary, created_at, updated_at, resolved_at)
VALUES (1, 1, 1, 1, NULL, 'Screen has no signal', 'The screen in room Spruce stays black.',
        'NEW', 'HIGH', NULL, NOW() - INTERVAL '1 day', NOW() - INTERVAL '1 day', NULL),
       (1, 3, 2, 2, 4, 'Paper jam on the first floor', 'The printer reports a paper jam.',
        'ASSIGNED', 'MEDIUM', NULL, NOW() - INTERVAL '4 days', NOW() - INTERVAL '3 days', NULL),
       (1, 4, 1, 3, 4, 'Wi-Fi keeps disconnecting', 'Reported by phone: The connection drops every few minutes.',
        'IN_PROGRESS', 'URGENT', NULL, NOW() - INTERVAL '3 days', NOW() - INTERVAL '1 day', NULL),
       (1, 1, NULL, 3, 5, 'Projector maintenance', 'Internal ticket: The projector in room Linden is too loud.',
        'ON_HOLD', 'LOW', NULL, NOW() - INTERVAL '12 days', NOW() - INTERVAL '9 days', NULL),
       (1, 5, 1, 1, 4, 'Monitor for Wednesday', 'I need a second screen.',
        'RESOLVED', 'LOW', 'The monitor is ready at reception.',
        NOW() - INTERVAL '8 days', NOW() - INTERVAL '6 days', NOW() - INTERVAL '6 days'),
       (1, 3, 2, 2, 5, 'Scanner does not send emails', 'Scanned pages do not arrive.',
        'CLOSED', 'MEDIUM', 'The server address in the scanner was outdated and has been corrected.',
        NOW() - INTERVAL '40 days', NOW() - INTERVAL '36 days', NOW() - INTERVAL '37 days'),
       (1, 2, 2, 2, NULL, 'Set up room for workshop', 'Please arrange 20 chairs in a circle.',
        'CLOSED', 'MEDIUM', NULL, NOW() - INTERVAL '20 days', NOW() - INTERVAL '19 days', NULL),
       (2, 7, 7, 7, NULL, 'No Wi-Fi on laptop', 'My laptop cannot find the network.',
        'NEW', 'MEDIUM', NULL, NOW() - INTERVAL '2 days', NOW() - INTERVAL '2 days', NULL);

INSERT INTO ticket_history (ticket_id, user_id, from_status, to_status, reason, created_at)
VALUES (1, 1, NULL, 'NEW', NULL, NOW() - INTERVAL '1 day'),
       (2, 2, NULL, 'NEW', NULL, NOW() - INTERVAL '4 days'),
       (2, 3, 'NEW', 'ASSIGNED', NULL, NOW() - INTERVAL '3 days'),
       (3, 3, NULL, 'NEW', NULL, NOW() - INTERVAL '3 days'),
       (3, 3, 'NEW', 'ASSIGNED', NULL, NOW() - INTERVAL '2 days'),
       (3, 4, 'ASSIGNED', 'IN_PROGRESS', NULL, NOW() - INTERVAL '1 day'),
       (4, 3, NULL, 'NEW', NULL, NOW() - INTERVAL '12 days'),
       (4, 3, 'NEW', 'ASSIGNED', NULL, NOW() - INTERVAL '11 days'),
       (4, 5, 'ASSIGNED', 'IN_PROGRESS', NULL, NOW() - INTERVAL '10 days'),
       (4, 5, 'IN_PROGRESS', 'ON_HOLD', 'Spare part has been ordered.', NOW() - INTERVAL '9 days'),
       (5, 1, NULL, 'NEW', NULL, NOW() - INTERVAL '8 days'),
       (5, 3, 'NEW', 'ASSIGNED', NULL, NOW() - INTERVAL '7 days 12 hours'),
       (5, 4, 'ASSIGNED', 'IN_PROGRESS', NULL, NOW() - INTERVAL '7 days'),
       (5, 4, 'IN_PROGRESS', 'RESOLVED', NULL, NOW() - INTERVAL '6 days'),
       (6, 2, NULL, 'NEW', NULL, NOW() - INTERVAL '40 days'),
       (6, 3, 'NEW', 'ASSIGNED', NULL, NOW() - INTERVAL '39 days'),
       (6, 5, 'ASSIGNED', 'IN_PROGRESS', NULL, NOW() - INTERVAL '38 days'),
       (6, 5, 'IN_PROGRESS', 'RESOLVED', NULL, NOW() - INTERVAL '37 days'),
       (6, 2, 'RESOLVED', 'CLOSED', NULL, NOW() - INTERVAL '36 days'),
       (7, 2, NULL, 'NEW', NULL, NOW() - INTERVAL '20 days'),
       (7, 2, 'NEW', 'CLOSED', 'The workshop was cancelled.', NOW() - INTERVAL '19 days'),
       (8, 7, NULL, 'NEW', NULL, NOW() - INTERVAL '2 days');

INSERT INTO work_logs (ticket_id, user_id, note, minutes_spent, materials, created_at, updated_at)
VALUES (3, 4, 'Measured the signal strength at the desk.', 30, '', NOW() - INTERVAL '1 day', NOW() - INTERVAL '1 day'),
       (4, 5, 'Checked the fan, ordered a spare part.', 45, 'Fan', NOW() - INTERVAL '9 days', NOW() - INTERVAL '9 days'),
       (5, 4, 'Tested the monitor and took it to reception.', 15, 'HDMI cable', NOW() - INTERVAL '6 days', NOW() - INTERVAL '6 days'),
       (6, 5, 'Corrected the scanner settings.', 60, '', NOW() - INTERVAL '37 days', NOW() - INTERVAL '37 days');

INSERT INTO ratings (ticket_id, score, review, created_at)
VALUES (5, 5, 'The monitor was there on time.', NOW() - INTERVAL '5 days'),
       (6, 4, 'Took a while, but it works now.', NOW() - INTERVAL '36 days 12 hours');

INSERT INTO saved_reports (tenant_id, created_by, name, metric, date_from, date_to, service_id, status, is_shared)
VALUES (1, 6, 'Most requested services', 'TOP_SERVICES', CURRENT_DATE - 30, CURRENT_DATE, NULL, NULL, TRUE),
       (1, 6, 'Tickets per month', 'TICKETS_PER_MONTH', CURRENT_DATE - 90, CURRENT_DATE, NULL, NULL, FALSE);

INSERT INTO notifications (user_id, ticket_id, message, is_read, created_at)
VALUES (4, 2, 'The ticket "Paper jam on the first floor" was assigned to you.', FALSE, NOW() - INTERVAL '3 days'),
       (1, 5, 'Your ticket "Monitor for Wednesday" has been resolved.', TRUE, NOW() - INTERVAL '6 days');
