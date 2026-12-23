-- Name: Urwashi Sonwani
-- Roll Number: RU_25_11558
-- Unit Number: 5
-- Question Number: 5.1
-- Practical Title: PL/pgSQL Stored Procedure & Function Toolkit
-- Platform: PostgreSQL

DROP TABLE IF EXISTS salary_transaction, employee CASCADE;

CREATE TABLE employee (
    employee_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    employee_name VARCHAR(100) NOT NULL,
    department VARCHAR(80) NOT NULL,
    basic_pay NUMERIC(12,2) NOT NULL CHECK (basic_pay >= 0),
    allowance NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (allowance >= 0),
    deduction NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (deduction >= 0)
);

CREATE TABLE salary_transaction (
    transaction_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    employee_id INTEGER NOT NULL REFERENCES employee(employee_id),
    payroll_month DATE NOT NULL,
    gross_pay NUMERIC(12,2) NOT NULL,
    net_pay NUMERIC(12,2) NOT NULL,
    processed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(employee_id, payroll_month)
);

INSERT INTO employee(employee_name,department,basic_pay,allowance,deduction) VALUES
('Asha','IT',30000,5000,2000),
('Dev','IT',25000,4000,1500),
('Mira','HR',28000,3000,1000);

-- Function: calculate net salary.
CREATE OR REPLACE FUNCTION calculate_net_salary(
    p_basic NUMERIC, p_allowance NUMERIC, p_deduction NUMERIC
) RETURNS NUMERIC
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_basic IS NULL OR p_allowance IS NULL OR p_deduction IS NULL THEN
        RAISE EXCEPTION 'Salary inputs cannot be NULL';
    END IF;
    IF p_basic < 0 OR p_allowance < 0 OR p_deduction < 0 THEN
        RAISE EXCEPTION 'Salary inputs cannot be negative';
    END IF;
    IF p_basic + p_allowance < p_deduction THEN
        RAISE EXCEPTION 'Deduction cannot exceed gross salary';
    END IF;
    RETURN p_basic + p_allowance - p_deduction;
END;
$$;

-- Procedure: process payroll for all employees in a department.
CREATE OR REPLACE PROCEDURE process_department_payroll(
    p_department VARCHAR, p_payroll_month DATE
)
LANGUAGE plpgsql
AS $$
DECLARE
    emp RECORD;
    v_gross NUMERIC(12,2);
    v_net NUMERIC(12,2);
    processed_count INTEGER := 0;
    employee_cursor CURSOR FOR
        SELECT employee_id, basic_pay, allowance, deduction
        FROM employee
        WHERE department = p_department
        ORDER BY employee_id;
BEGIN
    IF p_department IS NULL OR p_payroll_month IS NULL THEN
        RAISE EXCEPTION 'Department and payroll month are required';
    END IF;

    OPEN employee_cursor;
    LOOP
        FETCH employee_cursor INTO emp;
        EXIT WHEN NOT FOUND;

        v_gross := emp.basic_pay + emp.allowance;
        v_net := calculate_net_salary(emp.basic_pay, emp.allowance, emp.deduction);

        INSERT INTO salary_transaction(employee_id,payroll_month,gross_pay,net_pay)
        VALUES (emp.employee_id, date_trunc('month',p_payroll_month)::date, v_gross, v_net)
        ON CONFLICT (employee_id,payroll_month)
        DO UPDATE SET gross_pay = EXCLUDED.gross_pay,
                      net_pay = EXCLUDED.net_pay,
                      processed_at = CURRENT_TIMESTAMP;
        processed_count := processed_count + 1;
    END LOOP;
    CLOSE employee_cursor;

    RAISE NOTICE 'Payroll processed for % employee(s) in department %',
                 processed_count, p_department;
EXCEPTION
    WHEN others THEN
        IF employee_cursor%ISOPEN THEN
            CLOSE employee_cursor;
        END IF;
        RAISE;
END;
$$;

-- Valid tests.
SELECT calculate_net_salary(30000,5000,2000) AS net_salary;
CALL process_department_payroll('IT','2026-12-01');
SELECT * FROM salary_transaction ORDER BY employee_id;

-- Invalid test examples (uncomment one at a time):
-- SELECT calculate_net_salary(-100,0,0);
-- SELECT calculate_net_salary(1000,0,1200);
-- CALL process_department_payroll(NULL,'2026-12-01');
