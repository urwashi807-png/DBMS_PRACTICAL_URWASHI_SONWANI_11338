-- Name: Urwashi Sonwani
-- Roll Number: RU_25_11558
-- Unit Number: 3
-- Question Number: 3.1
-- Practical Title: Academic Records: DDL, DML & Constraints
-- Platform: PostgreSQL

DROP TABLE IF EXISTS enrollment, course, faculty, student, department CASCADE;

CREATE TABLE department (
    department_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    department_name VARCHAR(80) NOT NULL UNIQUE
);
CREATE TABLE student (
    student_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    semester INTEGER NOT NULL CHECK (semester BETWEEN 1 AND 8),
    department_id INTEGER NOT NULL REFERENCES department(department_id)
);
CREATE TABLE faculty (
    faculty_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    faculty_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) UNIQUE,
    department_id INTEGER NOT NULL REFERENCES department(department_id)
);
CREATE TABLE course (
    course_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    credits INTEGER NOT NULL CHECK (credits BETWEEN 1 AND 6),
    department_id INTEGER NOT NULL REFERENCES department(department_id),
    faculty_id INTEGER REFERENCES faculty(faculty_id)
);
CREATE TABLE enrollment (
    enrollment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES student(student_id),
    course_id INTEGER NOT NULL REFERENCES course(course_id),
    enrolled_on DATE NOT NULL DEFAULT CURRENT_DATE,
    grade VARCHAR(2) CHECK (grade IN ('A+','A','B+','B','C','D','F')),
    UNIQUE(student_id, course_id)
);

-- Insert 3 departments.
INSERT INTO department(department_name) VALUES
('Computer Science'),('Electronics'),('Management');

-- Insert 8 students.
INSERT INTO student(student_name,email,semester,department_id) VALUES
('Asha','asha@college.edu',3,1),('Dev','dev@college.edu',3,1),
('Mira','mira@college.edu',4,1),('Rohan','rohan@college.edu',2,2),
('Isha','isha@college.edu',5,2),('Kabir','kabir@college.edu',3,3),
('Tara','tara@college.edu',1,3),('Neel','neel@college.edu',6,1);

-- Insert 4 faculty members.
INSERT INTO faculty(faculty_name,email,department_id) VALUES
('Dr. Mehta','mehta@college.edu',1),('Prof. Rao','rao@college.edu',1),
('Dr. Sen','sen@college.edu',2),('Prof. Das','das@college.edu',3);

-- Insert 6 courses.
INSERT INTO course(course_name,credits,department_id,faculty_id) VALUES
('DBMS',4,1,1),('Python',3,1,2),('Data Structures',4,1,1),
('Digital Electronics',4,2,3),('Business Studies',3,3,4),('SQL Lab',2,1,2);

-- Insert 12 enrolments.
INSERT INTO enrollment(student_id,course_id,grade) VALUES
(1,1,'A'),(1,2,'B+'),(2,1,'B'),(2,3,'A'),
(3,1,'A+'),(3,2,'A'),(4,4,'B'),(5,4,'A'),
(6,5,'B+'),(7,5,'A'),(8,3,'A'),(8,6,'A');

-- ALTER example: add a student contact column.
ALTER TABLE student ADD COLUMN phone VARCHAR(15);
ALTER TABLE student ADD CONSTRAINT student_phone_unique UNIQUE(phone);

-- UPDATE example.
UPDATE student SET phone = '9000000201' WHERE student_id = 1;
UPDATE enrollment SET grade = 'A' WHERE student_id = 2 AND course_id = 1;

-- DELETE example: delete one selected enrollment safely.
DELETE FROM enrollment WHERE student_id = 8 AND course_id = 6;

-- Constraint demonstration: invalid semester / duplicate email / missing department
-- are rejected. Uncomment one statement at a time to test.
-- INSERT INTO student(student_name,email,semester,department_id)
-- VALUES ('Wrong Semester','wrong@college.edu',10,1);
-- INSERT INTO student(student_name,email,semester,department_id)
-- VALUES ('Duplicate Email','asha@college.edu',2,1);
-- INSERT INTO student(student_name,email,semester,department_id)
-- VALUES ('Invalid Department','invalid@college.edu',2,999);

SELECT 'Departments' AS table_name, COUNT(*) AS row_count FROM department
UNION ALL SELECT 'Students', COUNT(*) FROM student
UNION ALL SELECT 'Faculty', COUNT(*) FROM faculty
UNION ALL SELECT 'Courses', COUNT(*) FROM course
UNION ALL SELECT 'Enrollments', COUNT(*) FROM enrollment;
