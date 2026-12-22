--
SELECT * FROM bookings WHERE booking_id = 100;
SELECT * FROM booking_items WHERE booking_id = 100;
SELECT copy_id, status FROM copies WHERE copy_id IN (1, 2);

--
BEGIN;
INSERT INTO bookings (booking_id, client_id, employee_id, created_at, status, comment)
VALUES (100, 1, 1, NOW(), 'active', 'Транзакция A');

INSERT INTO booking_items (booking_id, copy_id, rent_price, due_date)
VALUES (100, 1, 250.00, '2024-12-20'),
       (100, 2, 250.00, '2024-12-20');

UPDATE copies SET status = 'rented' WHERE copy_id IN (1, 2);
COMMIT;

--
SELECT * FROM bookings WHERE booking_id = 100;
SELECT * FROM booking_items WHERE booking_id = 100;
SELECT copy_id, status FROM copies WHERE copy_id IN (1, 2);

--
SELECT * FROM bookings WHERE booking_id = 101;
SELECT * FROM booking_items WHERE booking_id = 101;

--
BEGIN;
INSERT INTO bookings (booking_id, client_id, employee_id, created_at, status, comment)
VALUES (101, 2, 2, NOW(), 'active', 'Транзакция B');
SELECT * FROM bookings WHERE booking_id = 101;

--
BEGIN;
INSERT INTO bookings (booking_id, client_id, employee_id, created_at, status, comment)
VALUES (101, 2, 2, NOW(), 'active', 'Транзакция B');
INSERT INTO booking_items (booking_id, copy_id, rent_price, due_date)
VALUES (101, 9999, 100.00, '2024-12-25');

--
ROLLBACK;
SELECT * FROM bookings WHERE booking_id = 101;
SELECT * FROM booking_items WHERE booking_id = 101;
