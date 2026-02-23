# 📊 Olist E-Commerce: Del Dato Sucio al Insight de Negocio con SQL

> **Stack:** Google BigQuery · Standard SQL  
> **Rol objetivo:** Data Analyst Jr / Data Scientist Jr

---

## Problema de Negocio

Olist es un marketplace brasileño que conecta vendedores con los principales
e-commerce del país. Su dataset público contiene años de datos transaccionales
con múltiples inconsistencias: fechas faltantes, texto sin normalizar y campos
nulos con significado de negocio.

Este proyecto audita, limpia y analiza ese dataset completamente dentro del
motor de base de datos, sin depender de Python o herramientas externas de
transformación.

---

## Objetivo Técnico

Demostrar dominio avanzado de SQL nativo en BigQuery realizando un flujo
completo de Data Quality → Cleaning → EDA, haciendo uso de CTEs encadenadas
y Window Functions para responder preguntas de negocio concretas.

---

## Dataset

| Campo      | Detalle                                                         |
|------------|-----------------------------------------------------------------|
| Fuente     | [Kaggle — Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) |
| Tablas     | 4 (orders, order_items, customers, reviews)                     |
| Registros  | ~99.000 pedidos / ~112.000 items                                |
| Período    | Septiembre 2016 – Agosto 2018                                   |
| Licencia   | CC BY-NC-SA 4.0                                                 |

---

## Estructura del Repositorio
```
olist-sql-eda/
├── README.md
├── assets/
│   ├── tendencia_mom.png
│   ├── segmentacion_rfm.png
│   └── logistica_estados.png
├── docs/
│   ├── schema.md        # Esquema de la base de datos y relaciones
│   └── findings.md      # Hallazgos detallados con capturas
└── sql/
    ├── 01_quality_check.sql   # Fase 1: Auditoría de calidad
    ├── 02_cleaning.sql        # Fase 2: Limpieza y estandarización
    └── 03_analysis.sql        # Fase 3: Análisis avanzado
```

---

## Flujo del Proyecto
```
[Tablas RAW] → Fase 1: Auditoría → Fase 2: Cleaning → [Tablas Clean] → Fase 3: Análisis
```

---

## Fase 1 · Auditoría de Calidad

Radiografía completa del dataset antes de cualquier modificación.

| Check | Resultado |
|---|---|
| Duplicados en orders | 0 duplicados |
| NULLs en fechas de entrega | 2.965 — corresponden a pedidos no entregados |
| NULLs en reviews | 88% sin título, 59% sin mensaje |
| Precios inválidos | 0 — rango válido $0.85 a $6.735 |
| Typos en ciudades | Sin typos detectables |

**Funciones clave:** `COUNTIF`, `IS NULL`, `HAVING`, `LIKE`, `SUM() OVER()`

---

## Fase 2 · Limpieza & Estandarización

Creación de 3 tablas limpias mediante CTEs encadenadas.

| Tabla | Transformaciones aplicadas |
|---|---|
| `orders_clean` | `COALESCE` en fechas, `DATE_DIFF` para días de entrega |
| `reviews_clean` | NULLs → `'Sin comentario'`, `TRIM` + `LOWER` |
| `customers_clean` | `INITCAP` en ciudades, `UPPER` en estados |

**Funciones clave:** `COALESCE`, `DATE_DIFF`, `TRIM`, `LOWER`, `INITCAP`, `UPPER`

---

## Fase 3 · Análisis Avanzado

Respuesta a preguntas de negocio con CTEs y Window Functions.

### Tendencia MoM
![Tendencia MoM](assets/tendencia_mom.png)

Crecimiento sostenido durante 2017 con pico en noviembre (+53%) por Black Friday.
Estabilización en ~$1M mensual en 2018.

### Segmentación RFM
![Segmentación RFM](assets/segmentacion_rfm.png)

| Segmento | Clientes | Ticket Promedio | Revenue Total |
|---|---|---|---|
| Platinum | 23.340 | $354.22 | $8.267.417 |
| Gold | 23.340 | $117.73 | $2.747.907 |
| Silver | 23.339 | $65.43 | $1.527.021 |
| Bronze | 23.339 | $29.10 | $679.152 |

### Logística por Estado
![Logística por Estado](assets/logistica_estados.png)

SP entrega en 8.7 días promedio vs RR en 29.3 días. Brecha de 3x entre
sur y norte del país.

---

## Hallazgos Clave

**1. Los datos de 2016 son incompletos**  
El análisis de tendencia es confiable a partir de febrero 2017. Los primeros
meses tienen volumen mínimo y no son representativos.

**2. Los NULLs en fechas de entrega son lógica de negocio**  
Un pedido cancelado nunca va a tener fecha de entrega. Identificar esto
antes de limpiar evita eliminar información válida.

**3. Concentración de revenue en clientes Platinum**  
El 25% top de clientes genera el 62% de los ingresos totales. Una estrategia
de retención focalizada en ese segmento tendría alto impacto en el negocio.

**4. Brecha logística norte-sur**  
La infraestructura del norte del país es un cuello de botella claro.
São Paulo triplica en velocidad de entrega a Roraima.

---

## Documentación

- 📊 [Esquema de la base de datos](docs/schema.md)
- 🔍 [Hallazgos detallados](docs/findings.md)

---

## Habilidades Demostradas

`SQL Avanzado` · `Window Functions` · `CTEs` · `Data Quality` ·
`BigQuery` · `Segmentación de Clientes` · `EDA` · `Análisis de Negocio`

---

## Autor

**Franco Valentin Guerrero** · [LinkedIn](https://www.linkedin.com/in/fguerrero99/) · [GitHub](https://github.com/franvg99)