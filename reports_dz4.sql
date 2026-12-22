SELECT
    DATE_TRUNC('month', b.created_at) AS month,
    e.employee_id,
    e.full_name,
    COUNT(DISTINCT b.booking_id) AS bookings_count
FROM bookings b
JOIN employees e ON e.employee_id = b.employee_id
WHERE b.created_at >= '2024-11-01'
  AND b.created_at <  '2024-12-01'
GROUP BY DATE_TRUNC('month', b.created_at), e.employee_id, e.full_name
HAVING COUNT(DISTINCT b.booking_id) >= 3
ORDER BY month, e.employee_id;

WITH overdue AS (
    SELECT
        bi.booking_item_id,
        b.employee_id,
        bi.copy_id,
        bi.due_date,
        bi.return_date,
        (DATE '2024-12-01' - bi.due_date) AS overdue_days
    FROM booking_items bi
    JOIN bookings b ON b.booking_id = bi.booking_id
    WHERE b.created_at <= DATE '2024-12-01'
      AND bi.due_date < DATE '2024-12-01'
      AND (bi.return_date IS NULL OR bi.return_date > DATE '2024-12-01')
)
SELECT *
FROM overdue
WHERE overdue_days > (SELECT AVG(overdue_days) FROM overdue)
ORDER BY overdue_days DESC;

SELECT
    b.created_at AS event_time,
    'бронь создана' AS event_type,
    NULL::INT AS copy_id
FROM bookings b
UNION ALL
SELECT
    bi.return_date::TIMESTAMP AS event_time,
    'экземпляр возвращён' AS event_type,
    bi.copy_id
FROM booking_items bi
WHERE bi.return_date IS NOT NULL
ORDER BY event_time;
