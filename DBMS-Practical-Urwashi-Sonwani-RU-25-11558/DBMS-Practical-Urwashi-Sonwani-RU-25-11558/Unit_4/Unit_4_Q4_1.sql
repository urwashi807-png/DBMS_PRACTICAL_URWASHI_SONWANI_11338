-- Name: Urwashi Sonwani
-- Roll Number: RU_25_11558
-- Unit Number: 4
-- Question Number: 4.1
-- Practical Title: Functional Dependency & Candidate-Key Analyzer
-- Platform: PostgreSQL

-- UNIVERSITY_RECORD(Student_ID, Student_Name, Dept_ID, Dept_Name,
-- Course_ID, Course_Name, Faculty_ID, Faculty_Name, Grade)
-- Assumed functional dependencies:
-- Student_ID -> Student_Name, Dept_ID
-- Dept_ID -> Dept_Name
-- Course_ID -> Course_Name, Faculty_ID
-- Faculty_ID -> Faculty_Name
-- (Student_ID, Course_ID) -> Grade
--
-- Attribute closure of {Student_ID, Course_ID}:
-- Start: {Student_ID, Course_ID}
-- Student_ID adds Student_Name, Dept_ID; Dept_ID adds Dept_Name.
-- Course_ID adds Course_Name, Faculty_ID; Faculty_ID adds Faculty_Name.
-- Pair adds Grade. Therefore closure contains every attribute and the pair
-- is a candidate key (neither attribute alone determines all attributes).

DROP TABLE IF EXISTS university_record CASCADE;
CREATE TABLE university_record (
    student_id INTEGER NOT NULL,
    student_name VARCHAR(100) NOT NULL,
    dept_id INTEGER NOT NULL,
    dept_name VARCHAR(100) NOT NULL,
    course_id INTEGER NOT NULL,
    course_name VARCHAR(100) NOT NULL,
    faculty_id INTEGER NOT NULL,
    faculty_name VARCHAR(100) NOT NULL,
    grade VARCHAR(2) NOT NULL,
    PRIMARY KEY(student_id, course_id)
);

INSERT INTO university_record VALUES
(1,'Asha',10,'Computer Science',101,'DBMS',501,'Dr Mehta','A'),
(1,'Asha',10,'Computer Science',102,'Python',502,'Prof Rao','B+'),
(2,'Dev',10,'Computer Science',101,'DBMS',501,'Dr Mehta','B'),
(3,'Mira',20,'Mathematics',201,'Statistics',503,'Dr Sen','A');

-- Demonstrate the selected composite key and sample records.
SELECT * FROM university_record ORDER BY student_id, course_id;

-- Candidate key: (student_id, course_id).
-- Primary key: the selected candidate key declared above.
-- Superkeys: the candidate key plus any additional attribute(s).
-- Partial dependencies: Student_ID -> Student_Name, Dept_ID;
-- Course_ID -> Course_Name, Faculty_ID (parts of the composite key).
-- Transitive dependencies: Student_ID -> Dept_ID -> Dept_Name;
-- Course_ID -> Faculty_ID -> Faculty_Name.
--
-- This table is a teaching example of dependencies. A normalized design
-- would separate Student, Department, Course, Faculty and Enrollment tables.
