CREATE DATABASE buoi11_kha_1;

CREATE TABLE flights
(
    flight_id       SERIAL PRIMARY KEY,
    flight_name     VARCHAR(100),
    available_seats INT
);

CREATE TABLE bookings
(
    booking_id    SERIAL PRIMARY KEY,
    flight_id     INT REFERENCES flights (flight_id),
    customer_name VARCHAR(100)
);

INSERT INTO flights(flight_name, available_seats)
VALUES ('VN123', 3),
       ('VN456', 2);



CREATE OR REPLACE PROCEDURE insert_booking(
    p_flight_name VARCHAR,
    p_seat INT,
    p_name VARCHAR
)
    LANGUAGE plpgsql
AS
$$
DECLARE
    v_id        INT;
    v_available INT;

BEGIN

    BEGIN
        SELECT flight_id, available_seats
        INTO v_id, v_available
        FROM flights
        WHERE flight_name = p_flight_name;


        IF NOT FOUND THEN
            RAISE EXCEPTION
                'Không tồn tại chuyến bay %',
                p_flight_name;
        END IF;


        IF v_available < p_seat THEN
            RAISE EXCEPTION
                'Không đủ ghế. Còn %, cần %',
                v_available,
                p_seat;
        END IF;


        UPDATE flights
        SET available_seats = available_seats - p_seat
        WHERE flight_id = v_id;


        INSERT INTO bookings(flight_id,
                             customer_name)
        VALUES (v_id,
                p_name);

    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
END;
$$;

DROP PROCEDURE insert_booking(p_flight_name VARCHAR, p_seat INT, p_name VARCHAR);



CALL insert_booking(
        'VN123',
        1,
        'Nguyen Van A'
     );



CALL insert_booking('VN4566', 2, 'Nguyen Van B');


SELECT *
FROM bookings;
SELECT *
FROM flights;