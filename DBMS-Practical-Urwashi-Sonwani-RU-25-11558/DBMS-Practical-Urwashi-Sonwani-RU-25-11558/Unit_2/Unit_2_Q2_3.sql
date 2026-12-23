-- Name: Urwashi Sonwani
-- Roll Number: RU_25_11558
-- Unit Number: 2
-- Question Number: 2.3
-- Practical Title: Relational Algebra Query Workbench
-- Platform: PostgreSQL
-- Relations: STUDENT, DEPARTMENT, COURSE, ENROLLMENT

DROP TABLE IF EXISTS enrollment, course, student, department CASCADE;

CREATE TABLE department (
    dept_id INTEGER PRIMARY KEY,
    dept_name VARCHAR(80) NOT NULL UNIQUE
);
CREATE TABLE student (
    student_id INTEGER PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES department(dept_id)
);
CREATE TABLE course (
    course_id INTEGER PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES department(dept_id)
);
CREATE TABLE enrollment (
    student_id INTEGER REFERENCES student(student_id),
    course_id INTEGER REFERENCES course(course_id),
    grade VARCHAR(2),
    PRIMARY KEY(student_id, course_id)
);

INSERT INTO department VALUES (10,'Computer Science'),(20,'Mathematics');
INSERT INTO student VALUES
(1,'Asha',10),(2,'Dev',10),(3,'Mira',20),(4,'Rohan',10);
INSERT INTO course VALUES
(101,'DBMS',10),(102,'Python',10),(103,'Algorithms',10),(201,'Statistics',20);
INSERT INTO enrollment VALUES
(1,101,'A'),(1,102,'B'),(1,103,'A'),
(2,101,'B'),(2,102,'A'),
(3,201,'A'),(4,101,'C');

-- 1. Students of the Computer Science department.
-- Relational algebra: sigma(dept_name='Computer Science')(STUDENT join DEPARTMENT)
SELECT s.student_id, s.name
FROM student s JOIN department d USING (dept_id)
WHERE d.dept_name = 'Computer Science';

-- 2. Students enrolled in DBMS (course 101).
-- Relational algebra: STUDENT join sigma(course_id=101)(ENROLLMENT)
SELECT DISTINCT s.student_id, s.name
FROM student s JOIN enrollment e USING (student_id)
WHERE e.course_id = 101;

-- 3. Courses with no enrolments.
-- Relational algebra: COURSE - pi_course_id,title(COURSE join ENROLLMENT)
SELECT c.course_id, c.title
FROM course c
WHERE NOT EXISTS (SELECT 1 FROM enrollment e WHERE e.course_id = c.course_id);

-- 4. Students enrolled in every course offered by Computer Science.
-- Relational algebra uses division: ENROLLMENT ÷ CS_COURSES.
SELECT s.student_id, s.name
FROM student s
WHERE NOT EXISTS (
    SELECT 1 FROM course c
    JOIN department d ON d.dept_id = c.dept_id
    WHERE d.dept_name = 'Computer Science'
      AND NOT EXISTS (
          SELECT 1 FROM enrollment e
          WHERE e.student_id = s.student_id AND e.course_id = c.course_id
      )
);

-- 5. Students enrolled in either of two specified courses (101 or 102).
SELECT s.student_id, s.name
FROM student s JOIN enrollment e USING (student_id)
WHERE e.course_id = 101
UNION
SELECT s.student_id, s.name
FROM student s JOIN enrollment e USING (student_id)
WHERE e.course_id = 102;

-- Intermediate-result examples:
-- A. ENROLLMENT rows for course 101:
SELECT * FROM enrollment WHERE course_id = 101;
-- B. Computer Science course list:
SELECT c.course_id, c.title FROM course c
JOIN department d USING (dept_id) WHERE d.dept_name = 'Computer Science';
-- C. Student/course join:
SELECT s.name, c.title, e.grade
FROM student s JOIN enrollment e USING (student_id)
JOIN course c USING (course_id);
