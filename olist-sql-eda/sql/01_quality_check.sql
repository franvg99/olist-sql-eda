-- ============================================================
-- PROYECTO: Olist Brazilian E-Commerce - EDA & Limpieza SQL
-- Archivo : 01_quality_check.sql
-- Fase    : 1 - Auditoría de Calidad de Datos
-- Motor   : Google BigQuery (Standard SQL)
-- ============================================================


-- ------------------------------------------------------------
-- 00. EXPLORACIÓN INICIAL: Conteo de filas por tabla
-- ------------------------------------------------------------
SELECT 'orders'      AS tabla, COUNT(*) AS filas FROM `olist_raw.orders`
UNION ALL
SELECT 'order_items', COUNT(*) FROM `olist_raw.order_items`
UNION ALL
SELECT 'customers',   COUNT(*) FROM `olist_raw.customers`
UNION ALL
SELECT 'reviews',     COUNT(*) FROM `olist_raw.reviews`;


-- ------------------------------------------------------------
-- 01. DUPLICADOS: ¿Hay pedidos repetidos en orders?
-- Resultado esperado: 0 filas (sin duplicados)
-- ------------------------------------------------------------
SELECT
  order_id,
  COUNT(*) AS apariciones
FROM `olist_raw.orders`
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY apariciones DESC;


-- ------------------------------------------------------------
-- 02. NULOS: Mapa de valores faltantes en orders
-- Hallazgo: NULLs en fechas de entrega corresponden a pedidos
-- no entregados (cancelados, en tránsito, etc.)
-- ------------------------------------------------------------
SELECT
  COUNTIF(order_id IS NULL)                       AS nulos_order_id,
  COUNTIF(customer_id IS NULL)                    AS nulos_customer_id,
  COUNTIF(order_status IS NULL)                   AS nulos_status,
  COUNTIF(order_purchase_timestamp IS NULL)       AS nulos_fecha_compra,
  COUNTIF(order_approved_at IS NULL)              AS nulos_fecha_aprobacion,
  COUNTIF(order_delivered_carrier_date IS NULL)   AS nulos_fecha_carrier,
  COUNTIF(order_delivered_customer_date IS NULL)  AS nulos_fecha_entrega,
  COUNTIF(order_estimated_delivery_date IS NULL)  AS nulos_fecha_estimada
FROM `olist_raw.orders`;


-- ------------------------------------------------------------
-- 03. CATEGORÍAS: Distribución de estados de pedido
-- Incluye Window Function para calcular % sin subquery
-- Hallazgo: 8 estados distintos, sin typos ni inconsistencias
-- ------------------------------------------------------------
SELECT
  order_status,
  COUNT(*) AS cantidad,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS porcentaje
FROM `olist_raw.orders`
GROUP BY order_status
ORDER BY cantidad DESC;


-- ------------------------------------------------------------
-- 04. NULOS: Mapa de valores faltantes en reviews
-- Hallazgo: 88% sin título y 59% sin mensaje — NULLs con
-- significado (el cliente eligió no comentar)
-- ------------------------------------------------------------
SELECT
  COUNTIF(review_id IS NULL)               AS nulos_review_id,
  COUNTIF(order_id IS NULL)                AS nulos_order_id,
  COUNTIF(review_score IS NULL)            AS nulos_score,
  COUNTIF(review_comment_title IS NULL)    AS nulos_titulo,
  COUNTIF(review_comment_message IS NULL)  AS nulos_mensaje,
  COUNTIF(review_creation_date IS NULL)    AS nulos_fecha_creacion,
  COUNTIF(review_answer_timestamp IS NULL) AS nulos_fecha_respuesta
FROM `olist_raw.reviews`;


-- ------------------------------------------------------------
-- 05. RANGOS: Validación de precios en order_items
-- Hallazgo: Sin nulos ni precios inválidos. Rango $0.85 - $6.735
-- ------------------------------------------------------------
SELECT
  COUNT(*)                       AS total_filas,
  COUNTIF(price IS NULL)         AS nulos_price,
  COUNTIF(freight_value IS NULL) AS nulos_flete,
  COUNTIF(price <= 0)            AS precios_invalidos,
  COUNTIF(freight_value < 0)     AS flete_negativo,
  ROUND(MIN(price), 2)           AS precio_minimo,
  ROUND(MAX(price), 2)           AS precio_maximo,
  ROUND(AVG(price), 2)           AS precio_promedio
FROM `olist_raw.order_items`;


-- ------------------------------------------------------------
-- 06. STRINGS: Listado de ciudades para detección visual
-- Hallazgo: Todo en minúscula, consistente
-- ------------------------------------------------------------
SELECT
  customer_city,
  COUNT(*) AS cantidad
FROM `olist_raw.customers`
GROUP BY customer_city
ORDER BY customer_city ASC
LIMIT 50;


-- ------------------------------------------------------------
-- 07. TYPOS: Ciudades con una sola aparición
-- Candidatas a ser errores de tipeo
-- Hallazgo: Son municipios reales pequeños de Brasil
-- ------------------------------------------------------------
SELECT
  customer_city,
  COUNT(*) AS cantidad
FROM `olist_raw.customers`
GROUP BY customer_city
HAVING COUNT(*) = 1
ORDER BY customer_city ASC
LIMIT 50;


-- ------------------------------------------------------------
-- 08. VARIANTES: Búsqueda de typos en ciudades grandes
-- Hallazgo: Sin variantes ni typos en las 3 ciudades principales
-- ------------------------------------------------------------
SELECT
  customer_city,
  COUNT(*) AS cantidad
FROM `olist_raw.customers`
WHERE customer_city LIKE '%sao paulo%'
   OR customer_city LIKE '%rio de janeiro%'
   OR customer_city LIKE '%belo horizonte%'
GROUP BY customer_city
ORDER BY cantidad DESC;