
CREATE DATABASE IF NOT EXISTS tienda;
USE tienda;

CREATE TABLE IF NOT EXISTS productos (
    id     INT AUTO_INCREMENT PRIMARY KEY,   -- Identificador único
    nombre VARCHAR(100)   NOT NULL,          -- Nombre del producto
    precio DECIMAL(10, 2) NOT NULL,          -- Precio unitario
    stock  INT            NOT NULL           -- Unidades disponibles
);

-- Se eliminan los procedimientos previos para permitir re-ejecutar el script
DROP PROCEDURE IF EXISTS sp_insertar_producto;
DROP PROCEDURE IF EXISTS sp_actualizar_precio;
DROP PROCEDURE IF EXISTS sp_productos_stock_bajo;


DELIMITER $$

CREATE PROCEDURE sp_insertar_producto(
    IN p_nombre VARCHAR(100),
    IN p_precio DECIMAL(10, 2),
    IN p_stock  INT
)
BEGIN
    -- Se inserta el registro con los valores recibidos
    INSERT INTO productos (nombre, precio, stock)
    VALUES (p_nombre, p_precio, p_stock);
END$$


CREATE PROCEDURE sp_actualizar_precio(
    IN p_id           INT,
    IN p_nuevo_precio DECIMAL(10, 2)
)
BEGIN
    -- El WHERE garantiza que solo se modifique el producto indicado
    UPDATE productos
    SET precio = p_nuevo_precio
    WHERE id = p_id;
END$$



CREATE PROCEDURE sp_productos_stock_bajo(
    IN p_stock_minimo INT
)
BEGIN
    SELECT id, nombre, precio, stock
    FROM productos
    WHERE stock < p_stock_minimo
    ORDER BY stock ASC;   
END$$


-- Restauramos el delimitador estándar
DELIMITER ;

-- Ejemplo 1: Insertar productos nuevos
CALL sp_insertar_producto('Teclado mecánico', 120000.00, 15);
CALL sp_insertar_producto('Mouse inalámbrico', 65000.00, 4);
CALL sp_insertar_producto('Monitor 24 pulgadas', 580000.00, 2);


CALL sp_actualizar_precio(1, 135000.00);

CALL sp_productos_stock_bajo(5);

SELECT * FROM productos;
