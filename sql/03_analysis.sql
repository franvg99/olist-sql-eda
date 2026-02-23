-- ============================================================
-- PROYECTO: Olist Brazilian E-Commerce - EDA & Limpieza SQL
-- Archivo : 03_analysis.sql
-- Fase    : 3 - Análisis Avanzado y Métricas de Negocio
-- Motor   : Google BigQuery (Standard SQL)
-- ============================================================


-- ------------------------------------------------------------
-- 13. TENDENCIA MoM: Ingresos y pedidos mensuales
-- Pregunta: ¿Cómo creció el negocio mes a mes?
-- Window Functions: LAG() para traer valor del mes anterior
-- Hallazgo: Pico de Black Friday en noviembre 2017 (+53%).
--           Estabilización en ~$1M mensual en 2018.
-- Nota: Datos anteriores a febrero 2017 son incompletos
--       y deben excluirse de análisis de tendencia.
-- ------------------------------------------------------------
WITH ventas_mensuales AS (
  SELECT
    DATE_TRUNC(order_purchase_timestamp, MONTH) AS mes,
    COUNT(DISTINCT o.order_id)                  AS pedidos,
    ROUND(SUM(i.price + i.freight_value), 2)    AS ingresos
  FROM `olist_raw.orders_clean` o
  JOIN `olist_raw.order_items` i USING (order_id)
  WHERE o.order_status = 'delivered'
  GROUP BY mes
),

mom AS (
  SELECT
    mes,
    pedidos,
    ingresos,
    LAG(ingresos) OVER (ORDER BY mes)    AS ingresos_mes_anterior,
    ROUND(
      (ingresos - LAG(ingresos) OVER (ORDER BY mes))
      / NULLIF(LAG(ingresos) OVER (ORDER BY mes), 0) * 100
    , 2)                                 AS variacion_pct_mom
  FROM ventas_mensuales
)

SELECT * FROM mom
ORDER BY mes;


-- ------------------------------------------------------------
-- 14. SEGMENTACIÓN RFM: Clientes por valor de compra
-- Pregunta: ¿Qué segmento de clientes genera más revenue?
-- Window Function: NTILE(4) para dividir en cuartiles
-- Hallazgo: El 25% Platinum genera el 62% del revenue total
-- ------------------------------------------------------------
WITH metricas AS (
  SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id)                    AS frecuencia,
    ROUND(SUM(i.price), 2)                        AS valor_total,
    MAX(DATE(o.order_purchase_timestamp))         AS ultima_compra
  FROM `olist_raw.customers_clean` c
  JOIN `olist_raw.orders_clean` o USING (customer_id)
  JOIN `olist_raw.order_items` i USING (order_id)
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_unique_id
),

segmentado AS (
  SELECT
    *,
    NTILE(4) OVER (ORDER BY valor_total DESC) AS cuartil
  FROM metricas
)

SELECT
  CASE cuartil
    WHEN 1 THEN 'Platinum'
    WHEN 2 THEN 'Gold'
    WHEN 3 THEN 'Silver'
    ELSE        'Bronze'
  END                         AS segmento,
  COUNT(*)                    AS clientes,
  ROUND(AVG(valor_total), 2)  AS ticket_promedio,
  ROUND(SUM(valor_total), 2)  AS revenue_total
FROM segmentado
GROUP BY cuartil, segmento
ORDER BY cuartil;


-- ------------------------------------------------------------
-- 15. LOGÍSTICA: Tiempo promedio de entrega por estado
-- Pregunta: ¿Qué estados reciben sus pedidos más rápido?
-- Window Function: RANK() para rankear por velocidad
-- Hallazgo: SP entrega en 8.7 días vs RR en 29.3 días.
--           Brecha de 3x entre sur y norte del país.
-- ------------------------------------------------------------
WITH entregas_por_estado AS (
  SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id)          AS pedidos,
    ROUND(AVG(o.dias_hasta_entrega), 1) AS promedio_dias_entrega
  FROM `olist_raw.orders_clean` AS o
  JOIN `olist_raw.customers_clean` AS c USING (customer_id)
  WHERE o.order_status = 'delivered'
    AND o.dias_hasta_entrega > 0
  GROUP BY c.customer_state
),

ranking AS (
  SELECT
    *,
    RANK() OVER (ORDER BY promedio_dias_entrega ASC)  AS rank_mas_rapido,
    RANK() OVER (ORDER BY promedio_dias_entrega DESC) AS rank_mas_lento
  FROM entregas_por_estado
)

SELECT * FROM ranking
ORDER BY rank_mas_rapido;