SELECT DISTINCT city AS қала
FROM branches
ORDER BY city;

SELECT plate_number, manufacture_year, mileage_km, status
FROM cars
WHERE status = 'Available'
  AND branch_id IN (1, 2, 3)
ORDER BY mileage_km;

SELECT model_name, seats, fuel_type, transmission, daily_rate
FROM car_models
WHERE transmission = 'Automatic'
  AND (seats >= 7 OR fuel_type IN ('Hybrid', 'Electric'))
ORDER BY daily_rate DESC;


SELECT full_name, birth_date, city, registered_at
FROM customers
WHERE birth_date >= '2000-01-01'
  AND city NOT IN ('Алматы', 'Астана')
ORDER BY birth_date DESC;

SELECT rental_id, car_id, start_at, planned_end_at, status
FROM rentals
WHERE start_at BETWEEN '2026-06-01' AND '2026-08-31 23:59:59'
  AND status = 'Completed'
  AND planned_end_at - start_at >= INTERVAL '7 days'
ORDER BY start_at;

SELECT plate_number, manufacture_year, color
FROM cars
WHERE plate_number LIKE '% 02'
   OR plate_number LIKE '% 01'
ORDER BY plate_number;

SELECT fine_id, rental_id, fine_type, issued_at, amount
FROM fines
WHERE is_paid = FALSE
  AND amount > 10000
ORDER BY amount DESC;

SELECT car_id, service_date, service_type, cost
FROM maintenance
WHERE service_date >= '2026-01-01'
  AND (cost > 100000 OR service_type = 'Brake Service')
ORDER BY cost DESC;

SELECT
    r.rental_id,
    c.full_name,
    car.plate_number,
    r.start_at,
    r.planned_end_at,
    r.status
FROM rentals r
JOIN customers c ON r.customer_id = c.customer_id
JOIN cars car ON r.car_id = car.car_id
ORDER BY r.start_at DESC;



SELECT rental_id, customer_id, car_id, start_at, planned_end_at, status
FROM rentals
WHERE actual_end_at IS NULL
  AND status <> 'Cancelled'
ORDER BY start_at;

SELECT payment_id, rental_id, payment_type, amount, payment_method, paid_at
FROM payments
WHERE status = 'Paid'
ORDER BY amount DESC
LIMIT 10;

SELECT COUNT(*) AS барлық_көлік,
       COUNT(*) FILTER (WHERE status = 'Rented') AS жалда,
       COUNT(*) FILTER (WHERE status = 'Available') AS бос,
       ROUND(AVG(mileage_km)) AS орташа_жүрісі,
       MAX(mileage_km) AS ең_көп_жүріс,
       SUM(purchase_price) AS автопарк_құны
FROM cars;

SELECT SUM(amount) AS жалдау_түсімі,
       ROUND(AVG(amount)) AS орташа_чек,
       MIN(amount) AS ең_аз,
       MAX(amount) AS ең_көп
FROM payments
WHERE status = 'Paid'
  AND payment_type = 'Rent';

SELECT COUNT(*) AS барлық_жалдау,
       COUNT(*) FILTER (WHERE status = 'Completed') AS аяқталған,
       COUNT(*) FILTER (WHERE status = 'Cancelled') AS бас_тартылған,
       ROUND(AVG(EXTRACT(EPOCH FROM (actual_end_at - start_at)) / 86400) FILTER (WHERE status = 'Completed'), 1) AS орташа_күн
FROM rentals;

SELECT (SELECT SUM(cost) FROM maintenance) AS тқк_шығыны,
       (SELECT SUM(repair_cost) FROM repairs) AS жөндеу_барлығы,
       (SELECT SUM(repair_cost) FROM repairs WHERE paid_by = 'Company') AS компания_төлеген_жөндеу;

SELECT COUNT(*) AS айыппұл_саны,
       SUM(amount) AS сомасы,
       COUNT(*) FILTER (WHERE is_paid = FALSE) AS төленбеген,
       SUM(amount) FILTER (WHERE is_paid = FALSE) AS төленбеген_сома
FROM fines;

SELECT COUNT(*) AS полис_саны,
       ROUND(AVG(premium)) AS орташа_премия,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM rentals WHERE status <> 'Cancelled'), 1) AS сақтандырылған_пайызы
FROM insurance;

SELECT payment_method, COUNT(*) AS төлем_саны, SUM(amount) AS сомасы
FROM payments
WHERE status = 'Paid'
  AND payment_type = 'Rent'
GROUP BY payment_method
HAVING SUM(amount) > 10000000
ORDER BY сомасы DESC;

SELECT b.branch_name, COUNT(*) AS жалдау_саны
FROM rentals r
JOIN branches b ON b.branch_id = r.pickup_branch_id
WHERE r.status <> 'Cancelled'
GROUP BY b.branch_name
HAVING COUNT(*) >= 20
ORDER BY жалдау_саны DESC;

SELECT customer_id, COUNT(*) AS аяқталған_жалдау
FROM rentals
WHERE status = 'Completed'
GROUP BY customer_id
HAVING COUNT(*) >= 5
ORDER BY аяқталған_жалдау DESC;

SELECT service_type, COUNT(*) AS саны, SUM(cost) AS сомасы, ROUND(AVG(cost)) AS орташа
FROM maintenance
WHERE service_date >= '2026-01-01'
GROUP BY service_type
HAVING AVG(cost) > 50000
ORDER BY сомасы DESC;

SELECT fine_type, COUNT(*) AS саны, SUM(amount) AS сомасы
FROM fines
WHERE issued_at >= '2026-01-01'
GROUP BY fine_type
HAVING COUNT(*) >= 10
ORDER BY саны DESC;

SELECT damage_type, COUNT(*) AS саны, SUM(repair_cost) AS сомасы
FROM repairs
WHERE paid_by <> 'Insurance'
GROUP BY damage_type
HAVING SUM(repair_cost) > 500000
ORDER BY сомасы DESC;

SELECT c.plate_number, b.brand_name, m.model_name, cc.category_name, br.branch_name, c.status
FROM cars c
INNER JOIN car_models m ON m.model_id = c.model_id
INNER JOIN car_brands b ON b.brand_id = m.brand_id
INNER JOIN car_categories cc ON cc.category_id = m.category_id
INNER JOIN branches br ON br.branch_id = c.branch_id
ORDER BY cc.category_name, b.brand_name;

SELECT r.rental_id, cu.full_name AS клиент, b.brand_name || ' ' || m.model_name AS көлік,
       c.plate_number, e.full_name AS рәсімдеген, r.start_at, r.actual_end_at
FROM rentals r
INNER JOIN customers cu ON cu.customer_id = r.customer_id
INNER JOIN cars c ON c.car_id = r.car_id
INNER JOIN car_models m ON m.model_id = c.model_id
INNER JOIN car_brands b ON b.brand_id = m.brand_id
INNER JOIN employees e ON e.employee_id = r.employee_id
WHERE r.status = 'Completed'
ORDER BY r.start_at DESC
LIMIT 20;

SELECT rp.repair_id, c.plate_number, cu.full_name AS клиент, rp.damage_type, rp.severity, rp.repair_cost,
       COALESCE(i.coverage_type, 'Сақтандырусыз') AS сақтандыру, rp.paid_by, e.full_name AS тексерген
FROM repairs rp
JOIN rentals r ON r.rental_id = rp.rental_id
JOIN customers cu ON cu.customer_id = r.customer_id
JOIN cars c ON c.car_id = rp.car_id
JOIN employees e ON e.employee_id = rp.inspected_by
LEFT JOIN insurance i ON i.rental_id = r.rental_id
ORDER BY rp.repair_cost DESC;

SELECT cu.full_name, cu.city, cu.registered_at
FROM customers cu
LEFT JOIN rentals r ON r.customer_id = cu.customer_id
WHERE r.rental_id IS NULL
ORDER BY cu.registered_at;

SELECT b.brand_name, m.model_name, m.daily_rate
FROM car_models m
JOIN car_brands b ON b.brand_id = m.brand_id
LEFT JOIN cars c ON c.model_id = m.model_id
WHERE c.car_id IS NULL;

SELECT br.branch_name, COUNT(e.employee_id) AS қызметкер_саны
FROM employees e
RIGHT JOIN branches br ON br.branch_id = e.branch_id
GROUP BY br.branch_name
ORDER BY қызметкер_саны DESC;

DROP TABLE IF EXISTS cancelled_rentals_backup;

ROLLBACK;

