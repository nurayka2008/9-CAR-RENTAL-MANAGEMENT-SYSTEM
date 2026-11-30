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

SELECT COALESCE(mt.car_id, rp.car_id) AS car_id, mt.тқк_саны, mt.тқк_сомасы, rp.жөндеу_саны, rp.жөндеу_сомасы
FROM (SELECT car_id, COUNT(*) AS тқк_саны, SUM(cost) AS тқк_сомасы FROM maintenance GROUP BY car_id) mt
FULL OUTER JOIN (SELECT car_id, COUNT(*) AS жөндеу_саны, SUM(repair_cost) AS жөндеу_сомасы FROM repairs GROUP BY car_id) rp
     ON rp.car_id = mt.car_id
ORDER BY car_id;

SELECT cu.full_name, r1.rental_id AS бірінші, r1.actual_end_at AS қайтарды, r2.rental_id AS келесі, r2.start_at AS қайта_алды
FROM rentals r1
JOIN rentals r2 ON r2.customer_id = r1.customer_id
               AND r2.start_at > r1.actual_end_at
               AND r2.start_at <= r1.actual_end_at + INTERVAL '14 days'
JOIN customers cu ON cu.customer_id = r1.customer_id
WHERE r1.status = 'Completed'
  AND r2.status <> 'Cancelled'
ORDER BY cu.full_name, r1.start_at;

SELECT 'Кіріс: жалдау' AS бап, SUM(amount) AS сомасы FROM payments WHERE status = 'Paid' AND payment_type = 'Rent'
UNION ALL
SELECT 'Кіріс: айыппұл', SUM(amount) FROM payments WHERE status = 'Paid' AND payment_type = 'Fine'
UNION ALL
SELECT 'Кіріс: зақым өтемақысы', SUM(amount) FROM payments WHERE status = 'Paid' AND payment_type = 'Damage'
UNION ALL
SELECT 'Шығыс: ТҚК', -SUM(cost) FROM maintenance
UNION ALL
SELECT 'Шығыс: жөндеу (компания)', -SUM(repair_cost) FROM repairs WHERE paid_by = 'Company';

SELECT plate_number, manufacture_year, mileage_km,
       CASE
           WHEN mileage_km < 40000 THEN 'Жаңа'
           WHEN mileage_km < 90000 THEN 'Орташа'
           ELSE 'Тозған'
       END AS техникалық_күйі
FROM cars
ORDER BY mileage_km DESC;

SELECT CASE
           WHEN r.planned_end_at - r.start_at < INTERVAL '5 days' THEN '1. Қысқа (1–4 күн)'
           WHEN r.planned_end_at - r.start_at < INTERVAL '15 days' THEN '2. Орта (5–14 күн)'
           ELSE '3. Ұзақ мерзім (15+ күн)'
       END AS жалдау_түрі,
       COUNT(*) AS саны,
       SUM(p.amount) AS түсім,
       ROUND(AVG(p.amount)) AS орташа_чек
FROM rentals r
JOIN payments p ON p.rental_id = r.rental_id AND p.payment_type = 'Rent' AND p.status = 'Paid'
GROUP BY 1
ORDER BY 1;

SELECT CASE
           WHEN AGE(DATE '2026-11-27', birth_date) < INTERVAL '25 years' THEN '1. 25 жасқа дейін'
           WHEN AGE(DATE '2026-11-27', birth_date) < INTERVAL '35 years' THEN '2. 25–34'
           WHEN AGE(DATE '2026-11-27', birth_date) < INTERVAL '50 years' THEN '3. 35–49'
           ELSE '4. 50 және одан жоғары'
       END AS жас_тобы,
       COUNT(DISTINCT cu.customer_id) AS клиент,
       COUNT(r.rental_id) AS жалдау
FROM customers cu
LEFT JOIN rentals r ON r.customer_id = cu.customer_id AND r.status <> 'Cancelled'
GROUP BY 1
ORDER BY 1;

SELECT CASE
           WHEN actual_end_at > planned_end_at + INTERVAL '1 hour' THEN 'Кешіктіріп қайтарды'
           WHEN actual_end_at < planned_end_at - INTERVAL '1 day' THEN 'Ерте қайтарды'
           ELSE 'Уақытында'
       END AS қайтару,
       COUNT(*) AS саны
FROM rentals
WHERE status = 'Completed'
GROUP BY 1
ORDER BY саны DESC;

SELECT model_name, daily_rate,
       CASE
           WHEN daily_rate < 20000 THEN 'Бюджеттік'
           WHEN daily_rate < 40000 THEN 'Стандарт'
           WHEN daily_rate < 100000 THEN 'Бизнес'
           ELSE 'Люкс'
       END AS баға_деңгейі
FROM car_models
ORDER BY daily_rate;

WITH per AS (
    SELECT c.car_id, c.plate_number, b.brand_name || ' ' || m.model_name AS модель,
           TIMESTAMP '2026-11-27 12:00' - GREATEST(c.purchase_date, DATE '2025-12-01') AS кезең
    FROM cars c
    JOIN car_models m ON m.model_id = c.model_id
    JOIN car_brands b ON b.brand_id = m.brand_id
),
rented AS (
    SELECT car_id, SUM(LEAST(COALESCE(actual_end_at, TIMESTAMP '2026-11-27 12:00'), TIMESTAMP '2026-11-27 12:00') - start_at) AS жалда
    FROM rentals
    WHERE status IN ('Completed', 'Active')
    GROUP BY car_id
)
SELECT p.plate_number, p.модель,
       ROUND(EXTRACT(EPOCH FROM p.кезең) / 86400) AS барлық_күн,
       ROUND(EXTRACT(EPOCH FROM COALESCE(r.жалда, INTERVAL '0')) / 86400) AS жалдағы_күн,
       ROUND(EXTRACT(EPOCH FROM p.кезең - COALESCE(r.жалда, INTERVAL '0')) / 86400) AS бос_күн,
       ROUND(100 * EXTRACT(EPOCH FROM COALESCE(r.жалда, INTERVAL '0')) / EXTRACT(EPOCH FROM p.кезең), 1) AS пайдалану_пайызы
FROM per p
LEFT JOIN rented r ON r.car_id = p.car_id
ORDER BY бос_күн DESC;

WITH per AS (
    SELECT c.car_id, m.category_id,
           EXTRACT(EPOCH FROM TIMESTAMP '2026-11-27 12:00' - GREATEST(c.purchase_date, DATE '2025-12-01')) / 86400 AS барлық_күн
    FROM cars c
    JOIN car_models m ON m.model_id = c.model_id
),
rented AS (
    SELECT car_id,
           SUM(EXTRACT(EPOCH FROM LEAST(COALESCE(actual_end_at, TIMESTAMP '2026-11-27 12:00'), TIMESTAMP '2026-11-27 12:00') - start_at)) / 86400 AS жалдағы_күн
    FROM rentals
    WHERE status IN ('Completed', 'Active')
    GROUP BY car_id
)
SELECT cc.category_name, COUNT(*) AS көлік_саны,
       ROUND(SUM(p.барлық_күн)) AS барлық_күн,
       ROUND(SUM(COALESCE(r.жалдағы_күн, 0))) AS жалдағы_күн,
       ROUND(SUM(p.барлық_күн - COALESCE(r.жалдағы_күн, 0)) / COUNT(*)) AS бір_көліктің_бос_күні,
       ROUND(100 * SUM(COALESCE(r.жалдағы_күн, 0)) / SUM(p.барлық_күн), 1) AS пайдалану_пайызы
FROM per p
JOIN car_categories cc ON cc.category_id = p.category_id
LEFT JOIN rented r ON r.car_id = p.car_id
GROUP BY cc.category_name
ORDER BY пайдалану_пайызы DESC;

WITH rev AS (
    SELECT r.car_id, SUM(p.amount) AS түсім
    FROM payments p
    JOIN rentals r ON r.rental_id = p.rental_id
    WHERE p.status = 'Paid' AND p.payment_type = 'Rent'
    GROUP BY r.car_id
),
mt AS (
    SELECT car_id, SUM(cost) AS тқк
    FROM maintenance
    GROUP BY car_id
),
rp AS (
    SELECT car_id, SUM(repair_cost) AS жөндеу
    FROM repairs
    WHERE paid_by = 'Company'
    GROUP BY car_id
)
SELECT b.brand_name || ' ' || m.model_name AS модель,
       COUNT(*) AS көлік_саны,
       SUM(COALESCE(rev.түсім, 0)) AS түсім,
       SUM(COALESCE(mt.тқк, 0) + COALESCE(rp.жөндеу, 0)) AS шығын,
       SUM(COALESCE(rev.түсім, 0) - COALESCE(mt.тқк, 0) - COALESCE(rp.жөндеу, 0)) AS пайда,
       ROUND(SUM(COALESCE(rev.түсім, 0) - COALESCE(mt.тқк, 0) - COALESCE(rp.жөндеу, 0)) / COUNT(*)) AS бір_көлікке_пайда,
       RANK() OVER (ORDER BY SUM(COALESCE(rev.түсім, 0) - COALESCE(mt.тқк, 0) - COALESCE(rp.жөндеу, 0)) / COUNT(*) DESC) AS орны
FROM cars c
JOIN car_models m ON m.model_id = c.model_id
JOIN car_brands b ON b.brand_id = m.brand_id
LEFT JOIN rev ON rev.car_id = c.car_id
LEFT JOIN mt ON mt.car_id = c.car_id
LEFT JOIN rp ON rp.car_id = c.car_id
GROUP BY b.brand_name, m.model_name
ORDER BY орны;

WITH costs AS (
    SELECT DATE_TRUNC('month', service_date) AS ай, cost AS тқк, 0 AS жөндеу
    FROM maintenance
    UNION ALL
    SELECT DATE_TRUNC('month', reported_at), 0, repair_cost
    FROM repairs
    WHERE paid_by = 'Company'
)
SELECT TO_CHAR(ай, 'YYYY-MM') AS ай,
       SUM(тқк) AS тқк_шығыны,
       SUM(жөндеу) AS жөндеу_шығыны,
       SUM(тқк + жөндеу) AS барлығы
FROM costs
GROUP BY ай
ORDER BY ай;

WITH c AS (
    SELECT m.brand_id, c.car_id FROM cars c JOIN car_models m ON m.model_id = c.model_id
),
mt AS (SELECT car_id, SUM(cost) AS s FROM maintenance GROUP BY car_id),
rp AS (SELECT car_id, SUM(repair_cost) AS s FROM repairs GROUP BY car_id),
km AS (SELECT car_id, SUM(end_mileage - start_mileage) AS s FROM rentals WHERE status = 'Completed' GROUP BY car_id)
SELECT b.brand_name, COUNT(*) AS көлік_саны,
       SUM(COALESCE(mt.s, 0)) AS тқк,
       SUM(COALESCE(rp.s, 0)) AS жөндеу,
       ROUND(SUM(COALESCE(mt.s, 0) + COALESCE(rp.s, 0)) / COUNT(*)) AS бір_көлікке,
       ROUND(1000 * SUM(COALESCE(mt.s, 0) + COALESCE(rp.s, 0)) / NULLIF(SUM(km.s), 0)) AS мың_км_құны
FROM c
JOIN car_brands b ON b.brand_id = c.brand_id
LEFT JOIN mt ON mt.car_id = c.car_id
LEFT JOIN rp ON rp.car_id = c.car_id
LEFT JOIN km ON km.car_id = c.car_id
GROUP BY b.brand_name
ORDER BY бір_көлікке DESC;

SELECT TO_CHAR(DATE_TRUNC('month', r.start_at), 'YYYY-MM') AS ай,
       COUNT(*) AS жалдау_саны,
       SUM(p.amount) AS түсім
FROM rentals r
JOIN payments p ON p.rental_id = r.rental_id AND p.payment_type = 'Rent' AND p.status = 'Paid'
WHERE r.status IN ('Completed', 'Active')
GROUP BY 1
ORDER BY 1;

SELECT b.branch_name, b.city,
       COUNT(*) AS жалдау_саны,
       SUM(p.amount) AS түсім,
       ROUND(AVG(p.amount)) AS орташа_чек,
       ROUND(100.0 * SUM(p.amount) / SUM(SUM(p.amount)) OVER (), 1) AS үлесі_пайыз
FROM rentals r
JOIN branches b ON b.branch_id = r.pickup_branch_id
JOIN payments p ON p.rental_id = r.rental_id AND p.payment_type = 'Rent' AND p.status = 'Paid'
GROUP BY b.branch_name, b.city
ORDER BY түсім DESC;

ALTER TABLE cars
ADD COLUMN IF NOT EXISTS total_revenue NUMERIC(14,2);

UPDATE cars c
SET total_revenue = COALESCE((SELECT SUM(p.amount)
                              FROM payments p
                              JOIN rentals r ON r.rental_id = p.rental_id
                              WHERE r.car_id = c.car_id
                                AND p.status = 'Paid'
                                AND p.payment_type = 'Rent'), 0);

SELECT plate_number, total_revenue FROM cars ORDER BY total_revenue DESC;

ALTER TABLE customers ADD COLUMN is_vip BOOLEAN NOT NULL DEFAULT FALSE;

UPDATE customers
SET is_vip = TRUE
WHERE customer_id IN (SELECT customer_id
                      FROM rentals
                      WHERE status = 'Completed'
                      GROUP BY customer_id
                      HAVING COUNT(*) >= 5);

SELECT is_vip, COUNT(*) FROM customers GROUP BY is_vip;

BEGIN;

CREATE TABLE cancelled_rentals_backup AS
SELECT * FROM rentals
WHERE status = 'Cancelled'
  AND booked_at < '2026-06-01';

DELETE FROM rentals
WHERE rental_id IN (SELECT rental_id FROM cancelled_rentals_backup);

SELECT (SELECT COUNT(*) FROM cancelled_rentals_backup) AS көшірмеде,
       (SELECT COUNT(*) FROM rentals WHERE status = 'Cancelled') AS қалған_бас_тартулар;

COMMIT;

DROP TABLE IF EXISTS cancelled_rentals_backup;

ROLLBACK;

