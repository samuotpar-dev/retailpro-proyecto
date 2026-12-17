-- Consulta 1: Vista base del proyecto (INNER JOIN)
-- Cruza ventas con clientes, productos y categorías. Es la fuente principal para Power BI.
SELECT
    v.fecha_venta,
    v.id_cliente,
    c.nombre                            AS nombre_cliente,
    c.ciudad,
    p.nombre_producto,
    cat.nombre_categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario      AS total_venta
FROM ventas v
INNER JOIN clientes   c   ON v.id_cliente   = c.id_cliente
INNER JOIN productos  p   ON v.id_producto  = p.id_producto
INNER JOIN categorias cat ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta, v.id_venta;
-- Hallazgo: devuelve las 10 ventas completas, ninguna se pierde en el cruce. Cada fila trae ciudad y categoría para agrupar y filtrar en Power BI.

-- Casos sin ventas, necesarios para las consultas 2 y 3
INSERT INTO clientes (id_cliente, nombre, email, ciudad, fecha_registro) VALUES
 (6, 'Julián Ortiz', 'julian@gmail.com', 'Salta',   '2024-03-20'),
 (7, 'Sofía Paz',    'sofia@gmail.com',  'Neuquén', '2024-03-22');

INSERT INTO productos (id_producto, nombre_producto, id_categoria, precio, stock, activo) VALUES
 (7, 'Webcam HD', 2, 65.00, 25, 1);

-- Consulta 2: Clientes sin ventas (LEFT JOIN)
-- Identifica clientes registrados que todavía no compraron.
SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes c
LEFT JOIN ventas v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;
-- Hallazgo: 2 clientes (Julián Ortiz y Sofía Paz) se registraron en marzo y nunca compraron. CRM puede contactarlos con una campaña de primera compra.

-- Consulta 3: Productos sin ventas (LEFT JOIN)
-- Identifica productos del catálogo que no tienen ninguna venta.
SELECT
    p.nombre_producto,
    cat.nombre_categoria,
    p.precio
FROM productos p
LEFT JOIN ventas v        ON p.id_producto  = v.id_producto
INNER JOIN categorias cat ON p.id_categoria = cat.id_categoria
WHERE v.id_venta IS NULL;
-- Hallazgo: 1 producto (Webcam HD, de Accesorios) no tiene ventas. Producto debería revisar su precio y su visibilidad, o lanzar una promoción.

-- Consulta 4: Consolidado por canal (UNION ALL)
-- Divide las ventas en dos períodos de marzo con una columna fija "canal" y suma el total de cada uno.
SELECT
    canal,
    SUM(total_venta) AS total_facturado
FROM (
    SELECT 'Hasta el 10 de marzo' AS canal, cantidad * precio_unitario AS total_venta
    FROM ventas
    WHERE fecha_venta <= '2024-03-10'
    UNION ALL
    SELECT 'Desde el 11 de marzo' AS canal, cantidad * precio_unitario AS total_venta
    FROM ventas
    WHERE fecha_venta > '2024-03-10'
) AS ventas_por_canal
GROUP BY canal;
-- Hallazgo: el período hasta el 10 de marzo facturó 3.620,00 y el posterior 2.824,00. La primera mitad del mes vendió más, sobre todo por la venta de 2.400,00 del día 5.
