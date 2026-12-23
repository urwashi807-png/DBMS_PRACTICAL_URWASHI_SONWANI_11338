-- Name: Urwashi Sonwani
-- Roll Number: RU_25_11558
-- Unit Number: 2
-- Question Number: 2.2
-- Practical Title: Relational Model, Keys & Integrity Constraints
-- Platform: PostgreSQL

DROP TABLE IF EXISTS student_response, question, exam, subject, student CASCADE;

CREATE TABLE student (
    student_id INTEGER PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    semester INTEGER NOT NULL CHECK (semester BETWEEN 1 AND 8)
);

CREATE TABLE subject (
    subject_id INTEGER PRIMARY KEY,
    subject_name VARCHAR(100) NOT NULL UNIQUE,
    credits INTEGER NOT NULL CHECK (credits BETWEEN 1 AND 6)
);

CREATE TABLE exam (
    exam_id INTEGER PRIMARY KEY,
    subject_id INTEGER NOT NULL REFERENCES subject(subject_id),
    exam_date DATE NOT NULL,
    max_marks INTEGER NOT NULL CHECK (max_marks > 0)
);

CREATE TABLE question (
    question_id INTEGER PRIMARY KEY,
    exam_id INTEGER NOT NULL REFERENCES exam(exam_id) ON DELETE CASCADE,
    question_text TEXT NOT NULL,
    marks INTEGER NOT NULL CHECK (marks > 0)
);

CREATE TABLE student_response (
    student_id INTEGER NOT NULL REFERENCES student(student_id),
    question_id INTEGER NOT NULL REFERENCES question(question_id),
    answer_text TEXT,
    marks_awarded NUMERIC(5,2) NOT NULL DEFAULT 0 CHECK (marks_awarded >= 0),
    PRIMARY KEY (student_id, question_id)
);

INSERT INTO student VALUES
(101,'Asha','asha@example.com',3),
(102,'Dev','dev@example.com',4);
INSERT INTO subject VALUES (201,'DBMS',4),(202,'Python',3);
INSERT INTO exam VALUES (301,201,'2026-12-10',100),(302,202,'2026-12-12',100);
INSERT INTO question VALUES
(401,301,'Define DBMS.',5),(402,301,'Explain primary key.',5),
(403,302,'What is a list?',5);
INSERT INTO student_response VALUES
(101,401,'Database management system',4),
(101,402,'A unique row identifier',5),
(102,403,'An ordered collection',5);

-- Candidate keys: student_id and email for STUDENT; subject_id and
-- subject_name for SUBJECT. Chosen primary keys are the *_id columns.
-- Composite candidate/primary key in STUDENT_RESPONSE: (student_id, question_id).
-- Domain integrity: CHECK and data types; entity integrity: PRIMARY KEY;
-- referential integrity: FOREIGN KEY.

-- Invalid case 1: duplicate email is rejected by UNIQUE.
-- Uncomment to test:
-- INSERT INTO student VALUES (103,'Test','asha@example.com',2);

-- Invalid case 2: unknown subject_id is rejected by the foreign key.
-- Uncomment to test:
-- INSERT INTO exam VALUES (399,999,'2026-12-20',100);

-- Invalid case 3: semester outside 1..8 is rejected by CHECK.
-- Uncomment to test:
-- INSERT INTO student VALUES (104,'Test 2','test2@example.com',10);

SELECT * FROM student_response ORDER BY student_id, question_id;
