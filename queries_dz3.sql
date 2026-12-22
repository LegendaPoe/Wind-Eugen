-- Запрос 1. Список первых 10 экземпляров дисков с названием фильма и инвентарным номером.
-- Показывает сотруднику экземпляры и их статус для сверки наличия.
-- Входные значения: LIMIT 10, сортировка по названию фильма, затем по copy_id.
-- Ожидаемый результат: 10 строк со столбцами copy_id, title, inventory_code, status.
-- Этот результат используем для страницы в ДЗ 7 (список экземпляров).
SELECT
    c.copy_id,
    f.title,
    c.inventory_code,
    c.status
FROM copies c
JOIN films f ON f.film_id = c.film_id
ORDER BY f.title ASC, c.copy_id ASC
LIMIT 10;

-- Запрос 2 (запуск 1). Поиск фильмов по фрагменту названия 'город' среди доступных экземпляров.
-- Показывает сотруднику доступные экземпляры по запросу клиента.
-- Входные значения: ILIKE '%город%', status = 'available'.
-- Ожидаемый результат: фильм 'Город на воде' и его доступный экземпляр INV-004.
SELECT
    f.title,
    c.copy_id,
    c.inventory_code,
    c.status
FROM films f
JOIN copies c ON c.film_id = f.film_id
WHERE f.title ILIKE '%город%'
  AND c.status = 'available'
ORDER BY f.title ASC, c.copy_id ASC;

-- Запрос 2 (запуск 2). Тот же поиск, но фрагмент 'ветер' и только доступные экземпляры.
-- Ожидаемый результат: 0 строк, так как оба экземпляра фильма 'Северный ветер' сейчас имеют статус rented.
-- Сравнение с запуском 1 показывает, как текст запроса и условие доступности меняют результат.
SELECT
    f.title,
    c.copy_id,
    c.inventory_code,
    c.status
FROM films f
JOIN copies c ON c.film_id = f.film_id
WHERE f.title ILIKE '%ветер%'
  AND c.status = 'available'
ORDER BY f.title ASC, c.copy_id ASC;

-- Запрос 3. Список операций (позиций броней) с длительностью выдачи и понятным статусом.
-- Показывает сотруднику все позиции: возвращенные и открытые (На руках).
-- Для открытых позиций return_date IS NULL, длительность считается до контрольной даты 2024-12-01.
-- Для возвращенных позиций длительность считается как return_date - due_date.
-- COALESCE заменяет NULL в дате возврата на текст 'не возвращён'.
-- Проверяем оба случая: return_date заполнена и return_date IS NULL.
-- Этот результат используем для страницы в ДЗ 7 (список операций/статусов).
SELECT
    bi.booking_item_id,
    f.title,
    c.inventory_code,
    bi.due_date,
    bi.return_date,
    CASE
        WHEN bi.return_date IS NOT NULL THEN (bi.return_date - bi.due_date)
        ELSE (DATE '2024-12-01' - bi.due_date)
    END AS days_duration,
    CASE
        WHEN bi.return_date IS NULL THEN 'На руках'
        ELSE 'Возвращён'
    END AS item_status,
    COALESCE(TO_CHAR(bi.return_date, 'YYYY-MM-DD'), 'не возвращён') AS return_info
FROM booking_items bi
JOIN bookings b ON b.booking_id = bi.booking_id
JOIN copies c ON c.copy_id = bi.copy_id
JOIN films f ON f.film_id = c.film_id
ORDER BY bi.booking_item_id;
