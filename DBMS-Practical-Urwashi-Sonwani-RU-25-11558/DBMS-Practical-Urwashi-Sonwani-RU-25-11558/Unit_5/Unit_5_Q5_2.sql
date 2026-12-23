-- Name: Urwashi Sonwani
-- Roll Number: RU_25_11558
-- Unit Number: 5
-- Question Number: 5.2
-- Practical Title: Automated Audit Trail Using Triggers
-- Platform: PostgreSQL

DROP TABLE IF EXISTS product_audit, product CASCADE;

CREATE TABLE product (
    product_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    stock_quantity INTEGER NOT NULL CHECK (stock_quantity >= 0),
    price NUMERIC(10,2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE product_audit (
    audit_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id INTEGER NOT NULL,
    operation_type VARCHAR(10) NOT NULL,
    old_stock INTEGER,
    new_stock INTEGER,
    old_price NUMERIC(10,2),
    new_price NUMERIC(10,2),
    changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    changed_by TEXT NOT NULL DEFAULT CURRENT_USER
);

CREATE OR REPLACE FUNCTION log_product_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        INSERT INTO product_audit
            (product_id,operation_type,old_stock,new_stock,old_price,new_price,changed_by)
        VALUES
            (OLD.product_id,'UPDATE',OLD.stock_quantity,NEW.stock_quantity,
             OLD.price,NEW.price,CURRENT_USER);
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO product_audit
            (product_id,operation_type,old_stock,new_stock,old_price,new_price,changed_by)
        VALUES
            (OLD.product_id,'DELETE',OLD.stock_quantity,NULL,
             OLD.price,NULL,CURRENT_USER);
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$;

CREATE TRIGGER product_update_delete_audit
AFTER UPDATE OR DELETE ON product
FOR EACH ROW EXECUTE FUNCTION log_product_change();

INSERT INTO product(product_name,stock_quantity,price) VALUES
('Keyboard',20,850),('Mouse',50,350);

-- Generate audit rows for an update and a delete.
UPDATE product SET stock_quantity = 18, price = 825 WHERE product_id = 1;
DELETE FROM product WHERE product_id = 2;

SELECT * FROM product_audit ORDER BY audit_id;

-- Example role setup. Run as a PostgreSQL administrator.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'inventory_manager') THEN
        CREATE ROLE inventory_manager;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'readonly_auditor') THEN
        CREATE ROLE readonly_auditor;
    END IF;
END;
$$;

GRANT SELECT, INSERT, UPDATE ON product TO inventory_manager;
GRANT SELECT ON product, product_audit TO readonly_auditor;
REVOKE DELETE ON product FROM inventory_manager;
REVOKE INSERT, UPDATE, DELETE ON product_audit FROM inventory_manager, readonly_auditor;

-- Permission demonstration (test after SET ROLE where the current account
-- is permitted to assume the role):
-- SET ROLE readonly_auditor;
-- SELECT * FROM product_audit; -- allowed
-- UPDATE product SET price = 1 WHERE product_id = 1; -- denied
-- RESET ROLE;
--
-- Least privilege: inventory_manager can manage product records but cannot
-- alter audit history; readonly_auditor can only read product/audit data.
