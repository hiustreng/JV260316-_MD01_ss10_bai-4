-- Bảng sản phẩm (Lưu kho)
CREATE TABLE products (
                          id SERIAL PRIMARY KEY,
                          name VARCHAR(100),
                          stock INT
);
CREATE TABLE orders (
                        id SERIAL PRIMARY KEY,
                        product_id INT REFERENCES products(id),
                        quantity INT
);
INSERT INTO products (name, stock) VALUES ('iPhone 15', 100);
CREATE OR REPLACE FUNCTION update_stock_on_order()
    RETURNS TRIGGER AS $$
BEGIN
    -- 1. Khi có ĐƠN HÀNG MỚI: Trừ kho
    IF (TG_OP = 'INSERT') THEN
        UPDATE products
        SET stock = stock - NEW.quantity
        WHERE id = NEW.product_id;

    ELSIF (TG_OP = 'UPDATE') THEN
        UPDATE products
        SET stock = stock + (OLD.quantity - NEW.quantity)
        WHERE id = NEW.product_id;

    ELSIF (TG_OP = 'DELETE') THEN
        UPDATE products
        SET stock = stock + OLD.quantity
        WHERE id = OLD.product_id;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER trg_manage_stock
    AFTER INSERT OR UPDATE OR DELETE ON orders
    FOR EACH ROW
EXECUTE FUNCTION update_stock_on_order();

INSERT INTO orders (product_id, quantity) VALUES (1, 10);
SELECT * FROM products;

UPDATE orders SET quantity = 15 WHERE id = 1;
SELECT * FROM products;

DELETE FROM orders WHERE id = 1;
SELECT * FROM products;