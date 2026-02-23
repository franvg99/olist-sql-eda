-- ============================================================
-- PROYECTO: Olist Brazilian E-Commerce - EDA & Limpieza SQL
-- Archivo : 02_cleaning.sql
-- Fase    : 2 - Limpieza y Estandarización
-- Motor   : Google BigQuery (Standard SQL)
-- ============================================================


-- ------------------------------------------------------------
-- 09. LIMPIEZA: Creación de orders_clean
-- Transformaciones aplicadas:
--   - COALESCE para tratar NULLs en fechas de entrega
--   - DATE_DIFF para calcular días hasta entrega
-- ------------------------------------------------------------
CREATE OR REPLACE TABLE `olist_raw.orders_clean` AS

WITH nulos_tratados AS (
  SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    COALESCE(order_approved_at, order_purchase_timestamp)                  AS order_approved_at,
    COALESCE(order_delivered_carrier_date, order_purchase_timestamp)       AS order_delivered_carrier_date,
    COALESCE(order_delivered_customer_date, order_estimated_delivery_date) AS order_delivered_customer_date,
    order_estimated_delivery_date
  FROM `olist_raw.orders`
),

columnas_calculadas AS (
  SELECT
    *,
    DATE_DIFF(
      DATE(order_delivered_customer_date),
      DATE(order_purchase_timestamp),
      DAY
    ) AS dias_hasta_entrega
  FROM nulos_tratados
)

SELECT * FROM columnas_calculadas;


-- ------------------------------------------------------------
-- 10. LIMPIEZA: Creación de reviews_clean
-- Transformaciones aplicadas:
--   - COALESCE para reemplazar NULLs por 'Sin comentario'
--   - TRIM + LOWER para normalizar texto libre
-- ------------------------------------------------------------
CREATE OR REPLACE TABLE `olist_raw.reviews_clean` AS

WITH nulos_tratados AS (
  SELECT
    review_id,
    order_id,
    review_score,
    COALESCE(review_comment_title, 'Sin comentario')   AS review_comment_title,
    COALESCE(review_comment_message, 'Sin comentario') AS review_comment_message,
    review_creation_date,
    review_answer_timestamp
  FROM `olist_raw.reviews`
),

texto_limpio AS (
  SELECT
    *,
    TRIM(LOWER(review_comment_title))   AS titulo_normalizado,
    TRIM(LOWER(review_comment_message)) AS mensaje_normalizado
  FROM nulos_tratados
)

SELECT * FROM texto_limpio;


-- ------------------------------------------------------------
-- 11. LIMPIEZA: Creación de customers_clean
-- Transformaciones aplicadas:
--   - INITCAP para normalizar nombres de ciudades
--   - UPPER para estandarizar códigos de estado
-- ------------------------------------------------------------
CREATE OR REPLACE TABLE `olist_raw.customers_clean` AS

WITH texto_normalizado AS (
  SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    TRIM(INITCAP(customer_city)) AS customer_city,
    UPPER(customer_state)        AS customer_state
  FROM `olist_raw.customers`
)

SELECT * FROM texto_normalizado;


-- ------------------------------------------------------------
-- 12. VERIFICACIÓN: Confirmar que las 3 tablas están limpias
-- Resultado esperado:
--   - orders_clean: 0 nulos en fechas
--   - reviews_clean: NULLs reemplazados por 'Sin comentario'
--   - customers_clean: 0 nulos en ciudad y estado
-- ------------------------------------------------------------
SELECT
  'orders_clean'   AS tabla,
  COUNT(*)         AS filas,
  COUNTIF(order_approved_at IS NULL)             AS nulos_aprobacion,
  COUNTIF(order_delivered_customer_date IS NULL) AS nulos_entrega
FROM `olist_raw.orders_clean`

UNION ALL

SELECT
  'reviews_clean',
  COUNT(*),
  COUNTIF(review_comment_title = 'Sin comentario'),
  COUNTIF(review_comment_message = 'Sin comentario')
FROM `olist_raw.reviews_clean`

UNION ALL

SELECT
  'customers_clean',
  COUNT(*),
  COUNTIF(customer_city IS NULL),
  COUNTIF(customer_state IS NULL)
FROM `olist_raw.customers_clean`;