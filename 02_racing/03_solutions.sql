-- Задача 1: Лучший автомобиль в каждом классе по средней позиции
WITH car_stats AS (
    SELECT 
        c.name AS car_name,
        c.class AS car_class,
        AVG(r.position) AS average_position,
        COUNT(r.race) AS race_count
    FROM Cars c
    JOIN Results r ON c.name = r.car
    GROUP BY c.name, c.class
),
min_positions AS (
    SELECT 
        car_class,
        MIN(average_position) AS min_avg_pos
    FROM car_stats
    GROUP BY car_class
)
SELECT 
    cs.car_name,
    cs.car_class,
    ROUND(cs.average_position::NUMERIC, 4) AS average_position,
    cs.race_count
FROM car_stats cs
JOIN min_positions mp 
    ON cs.car_class = mp.car_class 
    AND cs.average_position = mp.min_avg_pos
ORDER BY cs.average_position;

-- Задача 2: Абсолютный лидер по средней позиции
WITH car_stats AS (
    SELECT 
        c.name AS car_name,
        c.class AS car_class,
        AVG(r.position) AS average_position,
        COUNT(r.race) AS race_count,
        cl.country AS car_country
    FROM Cars c
    JOIN Results r ON c.name = r.car
    JOIN Classes cl ON c.class = cl.class
    GROUP BY c.name, c.class, cl.country
)
SELECT 
    car_name,
    car_class,
    ROUND(average_position::NUMERIC, 4) AS average_position,
    race_count,
    car_country
FROM car_stats
ORDER BY average_position ASC, car_name ASC
LIMIT 1;

-- Задача 3: Классы с наилучшей средней позицией + все их автомобили
WITH car_stats AS (
    SELECT 
        c.name AS car_name,
        c.class AS car_class,
        AVG(r.position) AS average_position,
        COUNT(r.race) AS race_count,
        cl.country AS car_country
    FROM Cars c
    JOIN Results r ON c.name = r.car
    JOIN Classes cl ON c.class = cl.class
    GROUP BY c.name, c.class, cl.country
),
class_avg AS (
    SELECT 
        car_class,
        AVG(average_position) AS class_avg_pos
    FROM car_stats
    GROUP BY car_class
),
best_classes AS (
    SELECT car_class
    FROM class_avg
    WHERE class_avg_pos = (SELECT MIN(class_avg_pos) FROM class_avg)
)
SELECT 
    cs.car_name,
    cs.car_class,
    ROUND(cs.average_position::NUMERIC, 4) AS average_position,
    cs.race_count,
    cs.car_country,
    SUM(cs.race_count) OVER (PARTITION BY cs.car_class) AS total_races
FROM car_stats cs
WHERE cs.car_class IN (SELECT car_class FROM best_classes)
ORDER BY cs.car_class, cs.car_name;

-- Задача 4: Автомобили, которые лучше среднего по своему классу (в классах с 2+ авто)
WITH car_stats AS (
    SELECT 
        c.name AS car_name,
        c.class AS car_class,
        AVG(r.position) AS average_position,
        COUNT(r.race) AS race_count,
        cl.country AS car_country
    FROM Cars c
    JOIN Results r ON c.name = r.car
    JOIN Classes cl ON c.class = cl.class
    GROUP BY c.name, c.class, cl.country
),
class_stats AS (
    SELECT 
        car_class,
        AVG(average_position) AS class_avg,
        COUNT(*) AS car_count
    FROM car_stats
    GROUP BY car_class
    HAVING COUNT(*) >= 2
)
SELECT 
    cs.car_name,
    cs.car_class,
    ROUND(cs.average_position::NUMERIC, 4) AS average_position,
    cs.race_count,
    cs.car_country
FROM car_stats cs
JOIN class_stats cls ON cs.car_class = cls.car_class
WHERE cs.average_position < cls.class_avg
ORDER BY cs.car_class, cs.average_position;

-- Задача 5: Классы с наибольшим количеством "слабых" автомобилей (позиция > 3.0)
WITH car_stats AS (
    SELECT 
        c.name AS car_name,
        c.class AS car_class,
        AVG(r.position) AS average_position,
        COUNT(r.race) AS race_count,
        cl.country AS car_country
    FROM Cars c
    JOIN Results r ON c.name = r.car
    JOIN Classes cl ON c.class = cl.class
    GROUP BY c.name, c.class, cl.country
),
low_pos_cars AS (
    SELECT 
        car_class,
        COUNT(*) AS low_position_count
    FROM car_stats
    WHERE average_position > 3.0
    GROUP BY car_class
),
max_low AS (
    SELECT MAX(low_position_count) AS max_count
    FROM low_pos_cars
)
SELECT 
    cs.car_name,
    cs.car_class,
    ROUND(cs.average_position::NUMERIC, 4) AS average_position,
    cs.race_count,
    cs.car_country,
    SUM(cs.race_count) OVER (PARTITION BY cs.car_class) AS total_races,
    lpc.low_position_count
FROM car_stats cs
JOIN low_pos_cars lpc ON cs.car_class = lpc.car_class
CROSS JOIN max_low ml
WHERE lpc.low_position_count = ml.max_count
ORDER BY lpc.low_position_count DESC, cs.car_name;
