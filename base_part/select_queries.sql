--1.Курсанты с активными договорами
SELECT s.last_name, s.first_name, c.contract_num
FROM public.students s
JOIN public.contracts c ON c.student_id = s.student_id
WHERE c.status = 'активен'
ORDER BY s.last_name, s.first_name, c.contract_num;

--2.Количество и сумма платежей по способам оплаты
SELECT payment_method,
       COUNT(*) AS payment_count,
       SUM(amount) AS total_amount
FROM public.payments
GROUP BY payment_method
ORDER BY total_amount DESC, payment_method;

--3.Сколько договоров заключено по каждой программе
SELECT p.program_name, COUNT(c.contract_id) AS contract_count
FROM public.training_programs p
LEFT JOIN public.contracts c ON c.program_id = p.program_id
GROUP BY p.program_id, p.program_name
ORDER BY contract_count DESC, p.program_name;

--4.Сколько курсантов с действующими договорами в каждой группе
SELECT g.group_code, COUNT(DISTINCT c.student_id) AS student_count
FROM public.study_groups g
LEFT JOIN public.contracts c ON c.group_id = g.group_id AND c.status = 'активен'
GROUP BY g.group_id, g.group_code
ORDER BY student_count DESC, g.group_code;

--5.Автомобили без назначенного инструктора
SELECT plate_number, brand_model, transmission
FROM public.vehicles
WHERE instructor_id IS NULL
ORDER BY plate_number;

--6.Сколько минут практики провёл каждый инструктор
SELECT i.last_name, i.first_name, SUM(l.duration_min) AS total_minutes
FROM public.instructors i
JOIN public.driving_lessons l ON l.instructor_id = i.instructor_id
WHERE l.status = 'проведено'
GROUP BY i.instructor_id, i.last_name, i.first_name
ORDER BY total_minutes DESC, i.instructor_id;

--7.Назначенные занятия с указанием автомобиля
SELECT l.lesson_datetime, v.plate_number, v.brand_model, l.duration_min
FROM public.driving_lessons l
JOIN public.vehicles v ON v.vehicle_id = l.vehicle_id
WHERE l.status = 'назначено'
ORDER BY l.lesson_datetime, l.lesson_id;

--8.Сколько занятий отменили на каждом маршруте
SELECT r.route_name, COUNT(l.lesson_id) AS cancelled_count
FROM public.training_routes r
JOIN public.driving_lessons l ON l.route_id = r.route_id
WHERE l.status = 'отменено'
GROUP BY r.route_id, r.route_name
ORDER BY cancelled_count DESC, r.route_name;

--9.Автомобили, для которых пока нет записей о ТО
SELECT v.plate_number, v.brand_model
FROM public.vehicles v
WHERE NOT EXISTS (
    SELECT 1
    FROM public.vehicle_maintenance m
    WHERE m.vehicle_id = v.vehicle_id
)
ORDER BY v.plate_number;

--10.Общие расходы на обслуживание каждого автомобиля, у которого было ТО
SELECT v.plate_number, v.brand_model, SUM(m.cost) AS maintenance_cost
FROM public.vehicles v
JOIN public.vehicle_maintenance m ON m.vehicle_id = v.vehicle_id
GROUP BY v.vehicle_id, v.plate_number, v.brand_model
ORDER BY maintenance_cost DESC, v.plate_number;

--11.Медицинские справки, просроченные на контрольную дату
SELECT s.last_name, s.first_name, m.cert_number, m.valid_until
FROM public.medical_certificates m
JOIN public.students s ON s.student_id = m.student_id
WHERE m.valid_until < DATE '2026-12-01'
ORDER BY m.valid_until, m.cert_number;

--12.Сколько первых попыток на каждом этапе были успешными или неуспешными
SELECT exam_stage, is_passed, COUNT(*) AS attempt_count
FROM public.exam_attempts
WHERE attempt_num = 1
GROUP BY exam_stage, is_passed
ORDER BY exam_stage, is_passed DESC;

--13.Кто успешно сдал этап экзамена со второй или последующей попытки
SELECT s.last_name, s.first_name, a.exam_stage, a.attempt_num, a.exam_date
FROM public.exam_attempts a
JOIN public.contracts c ON c.contract_id = a.contract_id
JOIN public.students s ON s.student_id = c.student_id
WHERE a.is_passed = TRUE AND a.attempt_num > 1
ORDER BY a.exam_date, a.attempt_id;

--14.Текущие и предыдущие штрафные баллы по каждому договору и этапу
SELECT c.contract_num, a.exam_stage, a.attempt_num, a.penalty_points,
       LAG(a.penalty_points) OVER (
           PARTITION BY a.contract_id, a.exam_stage
           ORDER BY a.attempt_num, a.attempt_id
       ) AS previous_penalty_points
FROM public.exam_attempts a
JOIN public.contracts c ON c.contract_id = a.contract_id
ORDER BY c.contract_num, a.exam_stage, a.attempt_num, a.attempt_id;

--15.Маршруты длиннее среднего среди маршрутов того же типа
SELECT r.route_name, r.location_type, r.length_km
FROM public.training_routes r
WHERE r.length_km > (
    SELECT AVG(other.length_km)
    FROM public.training_routes other
    WHERE other.location_type = r.location_type
)
ORDER BY r.location_type, r.length_km DESC, r.route_name;
