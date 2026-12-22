DROP TABLE IF EXISTS booking_items, bookings, copies, films, genres, clients, employees CASCADE;

CREATE TABLE genres (
    genre_id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    position VARCHAR(100) NOT NULL
);

CREATE TABLE clients (
    client_id SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(100)
);

CREATE TABLE films (
    film_id SERIAL PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    release_year SMALLINT NOT NULL CHECK (release_year BETWEEN 1900 AND 2025),
    duration_min SMALLINT NOT NULL CHECK (duration_min > 0),
    genre_id INT NOT NULL REFERENCES genres(genre_id)
);

CREATE TABLE copies (
    copy_id SERIAL PRIMARY KEY,
    film_id INT NOT NULL REFERENCES films(film_id),
    inventory_code VARCHAR(20) NOT NULL UNIQUE,
    status VARCHAR(20) NOT NULL DEFAULT 'available'
        CHECK (status IN ('available','rented','maintenance'))
);

CREATE TABLE bookings (
    booking_id SERIAL PRIMARY KEY,
    client_id INT NOT NULL REFERENCES clients(client_id),
    employee_id INT NOT NULL REFERENCES employees(employee_id),
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    status VARCHAR(20) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active','closed','cancelled')),
    comment TEXT
);

CREATE TABLE booking_items (
    booking_item_id SERIAL PRIMARY KEY,
    booking_id INT NOT NULL REFERENCES bookings(booking_id) ON DELETE CASCADE,
    copy_id INT NOT NULL REFERENCES copies(copy_id),
    rent_price NUMERIC(10,2) NOT NULL CHECK (rent_price >= 0),
    due_date DATE NOT NULL,
    return_date DATE NULL
);
