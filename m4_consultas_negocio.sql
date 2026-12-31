-- Consulta 1: Resumen mensual de ventas
SELECT
    MONTH(fecha_venta)                  AS mes,
    SUM(cantidad * precio_unitario)     AS total_facturado,
    COUNT(*)                            AS cantidad_pedidos,
    AVG(cantidad * precio_unitario)     AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta);

-- Consulta 2: Top 5 productos por total facturado
SELECT TOP 5
    id_producto,
    SUM(cantidad * precio_unitario)     AS total_facturado,
    SUM(cantidad)                       AS unidades_vendidas
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;

-- Consulta 3: Clientes recurrentes (más de un pedido)
SELECT
    id_cliente,
    COUNT(*)                            AS cantidad_pedidos,
    SUM(cantidad * precio_unitario)     AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;

-- Consulta 4: Total por producto comparado con el promedio de los totales por producto
WITH totales_por_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)
SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado > (SELECT AVG(total_facturado) FROM totales_por_producto)
            THEN 'Por encima'
        ELSE 'Por debajo'
    END                                 AS comparacion_con_promedio
FROM totales_por_producto
ORDER BY total_facturado DESC;

/* HALLAZGOS
1. En marzo se facturaron 6.444,00 en 10 pedidos, con un ticket promedio de 644,40.
2. El producto 1 factura 3.600,00, que es el 56% del total. El producto 2 vende más unidades (13), pero factura solo 364,00.
3. Los 5 clientes compraron 2 veces cada uno. El cliente 1 es el que más gasta (2.640,00, el 41% del total).
*/
