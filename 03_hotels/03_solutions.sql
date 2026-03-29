-- Задача 1: Клиенты с >2 бронирований в разных отелях
SELECT 
    cu.name,
    cu.email,
    cu.phone,
    COUNT(b.ID_booking) AS total_bookings,
    STRING_AGG(DISTINCT h.name, ', ' ORDER BY h.name) AS hotels,
    ROUND(AVG((b.check_out_date - b.check_in_date)::NUMERIC), 4) AS avg_stay_days
FROM Customer cu
JOIN Booking b ON cu.ID_customer = b.ID_customer
JOIN Room ro ON b.ID_room = ro.ID_room
JOIN Hotel h ON ro.ID_hotel = h.ID_hotel
GROUP BY cu.ID_customer, cu.name, cu.email, cu.phone
HAVING COUNT(b.ID_booking) > 2 
   AND COUNT(DISTINCT h.ID_hotel) > 1
ORDER BY total_bookings DESC;

-- Задача 2: Клиенты с >2 бронирований в разных отелях И потрачено >$500
SELECT 
    cu.ID_customer,
    cu.name,
    COUNT(b.ID_booking) AS total_bookings,
    ROUND(SUM(ro.price * (b.check_out_date - b.check_in_date))::NUMERIC, 2) AS total_spent,
    COUNT(DISTINCT ro.ID_hotel) AS unique_hotels
FROM Customer cu
JOIN Booking b ON cu.ID_customer = b.ID_customer
JOIN Room ro ON b.ID_room = ro.ID_room
GROUP BY cu.ID_customer, cu.name
HAVING COUNT(b.ID_booking) > 2 
   AND COUNT(DISTINCT ro.ID_hotel) > 1
   AND SUM(ro.price * (b.check_out_date - b.check_in_date)) > 500
ORDER BY total_spent ASC;

-- Задача 3: Категоризация отелей и предпочтения клиентов
WITH hotel_avg_price AS (
    SELECT 
        h.ID_hotel,
        h.name AS hotel_name,
        AVG(r.price) AS avg_price,
        CASE 
            WHEN AVG(r.price) < 175 THEN 'Дешевый'
            WHEN AVG(r.price) BETWEEN 175 AND 300 THEN 'Средний'
            ELSE 'Дорогой'
        END AS hotel_category
    FROM Hotel h
    JOIN Room r ON h.ID_hotel = r.ID_hotel
    GROUP BY h.ID_hotel, h.name
),
customer_bookings AS (
    SELECT 
        b.ID_customer,
        hap.hotel_category,
        hap.hotel_name
    FROM Booking b
    JOIN Room r ON b.ID_room = r.ID_room
    JOIN hotel_avg_price hap ON r.ID_hotel = hap.ID_hotel
),
customer_preference AS (
    SELECT 
        ID_customer,
        CASE 
            WHEN MAX(CASE WHEN hotel_category = 'Дорогой' THEN 1 ELSE 0 END) = 1 THEN 'Дорогой'
            WHEN MAX(CASE WHEN hotel_category = 'Средний' THEN 1 ELSE 0 END) = 1 THEN 'Средний'
            ELSE 'Дешевый'
        END AS preferred_hotel_type
    FROM customer_bookings
    GROUP BY ID_customer
)
SELECT 
    c.ID_customer,
    c.name,
    cp.preferred_hotel_type,
    STRING_AGG(DISTINCT cb.hotel_name, ',' ORDER BY cb.hotel_name) AS visited_hotels
FROM Customer c
JOIN customer_preference cp ON c.ID_customer = cp.ID_customer
JOIN customer_bookings cb ON c.ID_customer = cb.ID_customer
GROUP BY c.ID_customer, c.name, cp.preferred_hotel_type
ORDER BY 
    CASE cp.preferred_hotel_type
        WHEN 'Дешевый' THEN 1
        WHEN 'Средний' THEN 2
        WHEN 'Дорогой' THEN 3
    END,
    c.ID_customer;
