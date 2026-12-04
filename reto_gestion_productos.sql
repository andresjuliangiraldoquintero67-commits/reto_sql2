-- =====================================================================
-- RETO: GESTIÓN DE PRODUCTOS MEDIANTE PROCEDIMIENTOS ALMACENADOS
-- Motor: MySQL 8.x
-- Descripción: Procedimientos para insertar productos, actualizar
--              precios y reportar productos con stock bajo.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 0. PREPARACIÓN DEL ENTORNO
--    Se crea la base de datos y la tabla (si no existen) para que el
--    script pueda ejecutarse de principio a fin sin errores.
-- ---------------------------------------------------------------------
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


-- Cambiamos el delimitador para poder usar ';' dentro de los procedimientos
DELIMITER $$


-- =====================================================================
-- 1. PROCEDIMIENTO: sp_insertar_producto
-- ---------------------------------------------------------------------
-- Objetivo : Insertar un nuevo producto en la tabla productos.
-- Parámetros de entrada:
--   p_nombre -> Nombre del producto
--   p_precio -> Precio unitario del producto
--   p_stock  -> Cantidad inicial en inventario
-- Nota     : El campo id es AUTO_INCREMENT, por lo que no se recibe.
-- =====================================================================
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


-- =====================================================================
-- 2. PROCEDIMIENTO: sp_actualizar_precio
-- ---------------------------------------------------------------------
-- Objetivo : Actualizar el precio de un producto específico.
-- Parámetros de entrada:
--   p_id           -> ID del producto a modificar
--   p_nuevo_precio -> Nuevo precio que se asignará
-- =====================================================================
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


-- =====================================================================
-- 3. PROCEDIMIENTO: sp_productos_stock_bajo
-- ---------------------------------------------------------------------
-- Objetivo : Listar los productos cuyo stock sea menor a un valor dado.
-- Parámetros de entrada:
--   p_stock_minimo -> Umbral de stock; se muestran los productos con
--                     stock estrictamente menor a este valor.
-- =====================================================================
CREATE PROCEDURE sp_productos_stock_bajo(
    IN p_stock_minimo INT
)
BEGIN
    SELECT id, nombre, precio, stock
    FROM productos
    WHERE stock < p_stock_minimo
    ORDER BY stock ASC;   -- Primero los de menor existencia
END$$


-- Restauramos el delimitador estándar
DELIMITER ;


-- =====================================================================
-- EJEMPLOS DE EJECUCIÓN (CALL)
-- =====================================================================

-- Ejemplo 1: Insertar productos nuevos
CALL sp_insertar_producto('Teclado mecánico', 120000.00, 15);
CALL sp_insertar_producto('Mouse inalámbrico', 65000.00, 4);
CALL sp_insertar_producto('Monitor 24 pulgadas', 580000.00, 2);

-- Ejemplo 2: Actualizar el precio del producto con id = 1
CALL sp_actualizar_precio(1, 135000.00);

-- Ejemplo 3: Listar los productos con stock menor a 5 unidades
CALL sp_productos_stock_bajo(5);

-- Verificación general de la tabla
SELECT * FROM productos;
