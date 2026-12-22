CREATE INDEX IF NOT EXISTS idx_films_title ON films (title);

EXPLAIN ANALYZE
SELECT * FROM films WHERE title ILIKE '%ветер%';

EXPLAIN ANALYZE
SELECT * FROM films WHERE title LIKE 'Северный%';

DROP TABLE IF EXISTS events_report_import;

CREATE TABLE events_report_import (
    event_time TIMESTAMP,
    event_type TEXT,
    copy_id INT
);

SELECT COUNT(*) AS imported_rows FROM events_report_import;
