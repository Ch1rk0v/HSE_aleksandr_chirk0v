BEGIN;

-- собственно структура таблиц всех

CREATE TABLE groups (
    group_id INTEGER PRIMARY KEY,
    group_name VARCHAR(20) NOT NULL UNIQUE CHECK (TRIM(group_name) <> '')
);
-- студики
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL CHECK (TRIM(full_name) <> ''),
    birth_date DATE NOT NULL CHECK (birth_date < CURRENT_DATE),
    phone VARCHAR(20) NOT NULL CHECK (LENGTH(TRIM(phone)) >= 7),
    email VARCHAR(100) NOT NULL UNIQUE CHECK (email LIKE '_%@_%._%'),
    group_id INTEGER NOT NULL REFERENCES groups(group_id)
);
-- училки
CREATE TABLE teachers (
    teacher_id INTEGER PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL CHECK (TRIM(full_name) <> ''),
    birth_date DATE NOT NULL CHECK (birth_date < CURRENT_DATE),
    phone VARCHAR(20) NOT NULL CHECK (LENGTH(TRIM(phone)) >= 7),
    email VARCHAR(100) NOT NULL UNIQUE CHECK (email LIKE '_%@_%._%')
);

-- предметы
CREATE TABLE subjects (
    subject_id INTEGER PRIMARY KEY,
    subject_name VARCHAR(100) NOT NULL UNIQUE CHECK (TRIM(subject_name) <> ''),
    category VARCHAR(30) NOT NULL
        CHECK (category IN ('Математический', 'Гуманитарный', 'Биохим', 'Остальное'))
);

-- какой семестр какого года
CREATE TABLE semesters (
    semester_id INTEGER PRIMARY KEY,
    start_year INTEGER NOT NULL CHECK (start_year BETWEEN 1900 AND 2200),
    term_no INTEGER NOT NULL CHECK (term_no IN (1, 2)),
    UNIQUE (start_year, term_no)
);

-- курсы
CREATE TABLE courses (
    course_id INTEGER PRIMARY KEY,
    subject_id INTEGER NOT NULL REFERENCES subjects(subject_id) ON DELETE RESTRICT,
    teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    semester_id INTEGER NOT NULL REFERENCES semesters(semester_id),
    UNIQUE (subject_id, teacher_id, semester_id)
);

-- ключи для защиты
CREATE TABLE enrollments (
    student_id INTEGER REFERENCES students(student_id),
    course_id INTEGER REFERENCES courses(course_id),
    PRIMARY KEY (student_id, course_id)
);

-- оценки и их градация
CREATE TABLE grades (
    grade_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_id INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    work_type VARCHAR(30) NOT NULL
        CHECK (work_type IN ('Экзамен', 'Ответ')),
    work_no INTEGER NOT NULL DEFAULT 1 CHECK (work_no > 0),
    grade_date DATE NOT NULL DEFAULT CURRENT_DATE CHECK (grade_date <= CURRENT_DATE),
    grade INTEGER NOT NULL CHECK (grade BETWEEN 1 AND 5),
    FOREIGN KEY (student_id, course_id)
        REFERENCES enrollments(student_id, course_id),
    CHECK (work_type <> 'Экзамен' OR work_no = 1),
    UNIQUE (student_id, course_id, work_type, work_no)
);

CREATE VIEW calendar AS
SELECT semester_id, start_year, term_no,
       CASE WHEN term_no = 1 THEN make_date(start_year, 9, 1)
            ELSE make_date(start_year + 1, 2, 1) END AS starts_on,
       CASE WHEN term_no = 1 THEN make_date(start_year + 1, 1, 31)
            ELSE make_date(start_year + 1, 8, 31) END AS ends_on
FROM semesters;

-- ТИПА РЕАЛЬНЫЕ ДАННЫЕ

INSERT INTO groups (group_id, group_name) VALUES
    (1, 'ЮР-Зубрилы'), (2, 'ЮР-Бюджетники'), (3, 'ЮР-простые-смертные');

INSERT INTO students (student_id, full_name, birth_date, phone, email, group_id)
VALUES
    (1, 'Крышечкин Эдмунд Игоревич',     '2001-09-11', '+7 000 100-00-01', 'viking2001@mail.ru', 1),
    (2, 'Кольцекальмаров Израиль Израилевич',     '1988-07-12', '+7 000 100-00-02', 'BigYahu@mail.ru', 1),
    (3, 'Владленов Владлен Владленович ',   '1870-04-22', '+7 000 100-00-03', 'Vlad777@mail.ru', 1),
    (4, 'Богатырёв Пересвет Святогорович',    '2006-01-19', '+7 000 100-00-04', 'Bogatyrov@mail.ru', 2),
    (5, 'Великий Чингиз Ханович',   '1227-08-27', '+7 000 100-00-05', 'mongolSuper@gmail.com', 2),
    (6, 'Сергеев Семён Гейоргиевич',    '2006-02-27', '+7 000 100-00-06', 'semenG@yandex.com', 2),
    (7, 'Христос Иисус Иосифович', '0001-12-25', '+7 000 100-00-07', 'spasytel@mail.ru', 2);

INSERT INTO teachers (teacher_id, full_name, birth_date, phone, email)
VALUES
    (1, 'Кумовской Виктор Андрееевич', '1961-05-10', '+7 000 200-00-01', 'VictorKuma@mail.ru'),
    (2, 'Кумовская Ангелина Викторовна',     '1979-02-12', '+7 000 200-00-02', 'Angel@mail.ru'),
    (3, 'Кумовской Олег Викторович',  '1987-09-24', '+7 000 200-00-03', 'PoBlatu@mail.ru');

INSERT INTO subjects (subject_id, subject_name, category) VALUES
    (1, 'Первоосновы коррупционного дела',          'Математический'),
    (2, 'Анализ счёта ворон',          'Математический'),
    (3, 'Основы телепатии', 'Гуманитарный'),
    (4, 'Анатомия чемодана с бипками',       'Биохим'),
    (5, 'Теоретические основы воды',             'Гуманитарный'),
    (6, 'История выдыхания воздуха',           'Гуманитарный'),
    (7, 'Физическая культура',    'Остальное');

-- возможность определить предметы, по которым больше всего двоек в текущем семестре
INSERT INTO semesters (semester_id, start_year, term_no)
SELECT 2, EXTRACT(YEAR FROM CURRENT_DATE - INTERVAL '8 months')::INTEGER,
       CASE WHEN EXTRACT(MONTH FROM CURRENT_DATE) BETWEEN 2 AND 8
            THEN 2 ELSE 1 END;

-- возможность просматривать изменение среднего балла студента по годам обучения
INSERT INTO semesters (semester_id, start_year, term_no)
SELECT 1, start_year - 1, 2
FROM semesters WHERE semester_id = 2;

-- возможность выводить список преподавателей, которые преподавали более 3 предметов за последний год
INSERT INTO courses (course_id, subject_id, teacher_id, semester_id) VALUES
    (1, 1, 1, 1), (2, 5, 2, 1),
    (3, 1, 1, 2), (4, 2, 1, 2), (5, 3, 1, 2),
    (6, 4, 1, 2), (7, 5, 2, 2), (8, 6, 3, 2);

-- возможность определить группы, в которых средний балл выше, чем в других, по аналогичным предметам,
-- чтобы выявить наиболее эффективные методики преподавания или особенности состава группы
INSERT INTO enrollments (student_id, course_id)
SELECT s.student_id, c.course_id
FROM students AS s CROSS JOIN courses AS c
WHERE s.student_id <= 6;

-- возможность выводить список студентов по определённому предмету
INSERT INTO enrollments (student_id, course_id) VALUES (7, 3);

-- возможность выводить список студентов, которые имеют средний балл выше 4
-- по математическим предметам, но ниже 3 по гуманитарным
INSERT INTO grades (student_id, course_id, work_type, grade_date, grade)
SELECT v.student_id, v.course_id, 'Экзамен',
       CASE WHEN c.semester_id = 1
            THEN make_date(p.start_year + 1, 6, 10 + c.course_id)
            ELSE GREATEST(p.starts_on, CURRENT_DATE - (8 - c.course_id))
       END, v.grade
FROM (VALUES
    (1,1,5), (1,2,2), (1,3,5), (1,4,5), (1,5,5), (1,6,4), (1,7,2), (1,8,2),
    (2,1,5), (2,2,5), (2,3,5), (2,4,5), (2,5,5), (2,6,5), (2,7,5), (2,8,5),
    (3,1,3), (3,2,4), (3,3,4), (3,4,4), (3,5,3), (3,6,4), (3,7,4), (3,8,5),
    (4,1,3), (4,2,3), (4,3,3), (4,4,3), (4,5,3), (4,6,4), (4,7,2), (4,8,2),
    (5,1,4), (5,2,4), (5,3,4), (5,4,4), (5,5,4), (5,6,5), (5,7,5), (5,8,5),
    (6,1,4), (6,2,3), (6,3,3), (6,4,3), (6,5,4), (6,6,3), (6,7,5), (6,8,4)
) AS v(student_id, course_id, grade)
JOIN courses AS c ON c.course_id = v.course_id
JOIN calendar AS p ON p.semester_id = c.semester_id;

-- возможность выводить студентов, которые получили высший балл по всем своим экзаменам,
-- и преподавателей, которые вели эти предметы
INSERT INTO grades (student_id, course_id, work_type, grade_date, grade)
SELECT 2, 3, 'Ответ', GREATEST(starts_on, CURRENT_DATE - 10), 3
FROM calendar WHERE semester_id = 2;


-- ЗАПРОСЫ ИЗ ИСХОДНЫХ ДАННЫХ


-- Все кто ходил на «Первоосновы коррупционного дела»
SELECT DISTINCT s.student_id, s.full_name
FROM students AS s
JOIN enrollments AS e ON e.student_id = s.student_id
JOIN courses AS c ON c.course_id = e.course_id
JOIN subjects AS p ON p.subject_id = c.subject_id
WHERE p.subject_id = 1
ORDER BY s.full_name, s.student_id;

-- Что ведёт препод
SELECT DISTINCT p.subject_id, p.subject_name
FROM subjects AS p
JOIN courses AS c ON c.subject_id = p.subject_id
WHERE c.teacher_id = 1
ORDER BY p.subject_name;

-- Средний балл по предметам ВСЕМ
SELECT s.student_id, s.full_name, ROUND(AVG(g.grade), 2) AS avg_grade
FROM students AS s
JOIN grades AS g ON g.student_id = s.student_id
WHERE s.student_id = 1
GROUP BY s.student_id, s.full_name;

-- Самые крутые преподы по аверге
SELECT t.teacher_id, t.full_name, ROUND(AVG(g.grade), 2) AS avg_grade
FROM teachers AS t
JOIN courses AS c ON c.teacher_id = t.teacher_id
JOIN grades AS g ON g.course_id = c.course_id
GROUP BY t.teacher_id, t.full_name
ORDER BY AVG(g.grade) DESC, t.teacher_id;

-- сСамые загруженные преподы
SELECT t.teacher_id, t.full_name,
       COUNT(DISTINCT c.subject_id) AS subject_count
FROM teachers AS t
JOIN courses AS c ON c.teacher_id = t.teacher_id
JOIN calendar AS p ON p.semester_id = c.semester_id
WHERE p.starts_on <= CURRENT_DATE
  AND p.ends_on > CURRENT_DATE - INTERVAL '1 year'
GROUP BY t.teacher_id, t.full_name
HAVING COUNT(DISTINCT c.subject_id) > 3;

-- Страннеы люди у которых редний балл выше 4 по математическим предметам и ниже 3 по гуманитарным
SELECT s.student_id, s.full_name,
       ROUND(AVG(CASE WHEN p.category = 'Математический'
                      THEN g.grade END), 2) AS math_avg,
       ROUND(AVG(CASE WHEN p.category = 'Гуманитарный'
                      THEN g.grade END), 2) AS humanities_avg
FROM students AS s
JOIN grades AS g ON g.student_id = s.student_id
JOIN courses AS c ON c.course_id = g.course_id
JOIN subjects AS p ON p.subject_id = c.subject_id
GROUP BY s.student_id, s.full_name
HAVING AVG(CASE WHEN p.category = 'Математический' THEN g.grade END) > 4
   AND AVG(CASE WHEN p.category = 'Гуманитарный' THEN g.grade END) < 3;

-- Самые жоские предметы
CREATE VIEW twos_by_subject AS
SELECT p.subject_id, p.subject_name, COUNT(*) AS twos
FROM grades AS g
JOIN courses AS c ON c.course_id = g.course_id
JOIN subjects AS p ON p.subject_id = c.subject_id
JOIN calendar AS k ON k.semester_id = c.semester_id
WHERE g.grade = 2 AND CURRENT_DATE BETWEEN k.starts_on AND k.ends_on
  AND g.grade_date BETWEEN k.starts_on AND k.ends_on
GROUP BY p.subject_id, p.subject_name;

SELECT subject_name, twos
FROM twos_by_subject
WHERE twos = (SELECT MAX(twos) FROM twos_by_subject)
ORDER BY subject_name;

-- Все экзамены на пятёрочки
SELECT DISTINCT s.student_id, s.full_name AS student, p.subject_name,
       t.teacher_id, t.full_name AS teacher
FROM students AS s
JOIN enrollments AS e ON e.student_id = s.student_id
JOIN courses AS c ON c.course_id = e.course_id
JOIN subjects AS p ON p.subject_id = c.subject_id
JOIN teachers AS t ON t.teacher_id = c.teacher_id
WHERE s.student_id IN (
    SELECT a.student_id
    FROM enrollments AS a
    LEFT JOIN grades AS g ON g.student_id = a.student_id
                         AND g.course_id = a.course_id
                         AND g.work_type = 'Экзамен'
    GROUP BY a.student_id
    HAVING COUNT(*) = COUNT(g.grade) AND MIN(g.grade) = 5
)
ORDER BY s.student_id, p.subject_name, t.teacher_id;

-- Аверага оценки по всем годам
SELECT s.student_id, s.full_name, k.start_year,
       ROUND(AVG(g.grade), 2) AS avg_grade
FROM students AS s
JOIN grades AS g ON g.student_id = s.student_id
JOIN courses AS c ON c.course_id = g.course_id
JOIN semesters AS k ON k.semester_id = c.semester_id
WHERE s.student_id = 3
GROUP BY s.student_id, s.full_name, k.start_year
ORDER BY k.start_year;

-- Крутые группы по предмету
CREATE VIEW group_scores AS
SELECT c.semester_id, c.subject_id, s.group_id, AVG(g.grade) AS mean_grade
FROM grades AS g
JOIN students AS s ON s.student_id = g.student_id
JOIN courses AS c ON c.course_id = g.course_id
GROUP BY c.semester_id, c.subject_id, s.group_id;

SELECT a.semester_id, p.subject_name, gr.group_name,
       ROUND(a.mean_grade, 2) AS group_avg,
       ROUND(MAX(b.mean_grade), 2) AS best_other_avg
FROM group_scores AS a
JOIN group_scores AS b ON b.subject_id = a.subject_id
                      AND b.semester_id = a.semester_id
                      AND b.group_id <> a.group_id
JOIN subjects AS p ON p.subject_id = a.subject_id
JOIN groups AS gr ON gr.group_id = a.group_id
GROUP BY a.semester_id, p.subject_name, gr.group_name, a.mean_grade
HAVING a.mean_grade > MAX(b.mean_grade)
ORDER BY a.semester_id, p.subject_name;

-- СМЕНА ДАННЫХ

-- Пример добавления студента в группу
INSERT INTO students (student_id, full_name, birth_date, phone, email, group_id)
VALUES (8, 'Громов Никита Олегович', '2006-03-16',
        '+7 000 100-00-08', 'gromov@example.org', 2)
RETURNING student_id, full_name, group_id;

-- Изменение данных преподса
UPDATE teachers
SET email = 'anton.volkov@example.org'
WHERE teacher_id = 2
RETURNING teacher_id, full_name, email;

-- Удалдение лишних рпедметов
DELETE FROM subjects AS p
WHERE p.subject_id = 7
  AND NOT EXISTS (
      SELECT 1 FROM courses AS c WHERE c.subject_id = p.subject_id
  )
RETURNING p.subject_id, p.subject_name;

-- Изменение оценки
INSERT INTO grades (student_id, course_id, work_type, grade_date, grade)
SELECT e.student_id, c.course_id, 'Ответ', CURRENT_DATE, 4
FROM enrollments AS e
JOIN courses AS c ON c.course_id = e.course_id
JOIN calendar AS k ON k.semester_id = c.semester_id
WHERE e.student_id = 4 AND c.subject_id = 4 AND c.teacher_id = 1
  AND CURRENT_DATE BETWEEN k.starts_on AND k.ends_on
RETURNING student_id, course_id, work_type, grade_date, grade;

-- сохраняем
COMMIT;
