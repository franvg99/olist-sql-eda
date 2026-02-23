# Hallazgos del Análisis

Resultados obtenidos durante las 3 fases del proyecto.

---

## Fase 1 · Auditoría de Calidad

### Duplicados
Sin duplicados en la tabla `orders`. Cada pedido aparece exactamente una vez.

### NULLs en orders
| Campo | NULLs | Interpretación |
|---|---|---|
| `order_approved_at` | 160 | Pedidos nunca aprobados |
| `order_delivered_carrier_date` | 1.783 | Pedidos que nunca salieron al courier |
| `order_delivered_customer_date` | 2.965 | Pedidos que nunca llegaron al cliente |

> **Decisión tomada:** Los NULLs no son errores de carga. Corresponden a
> pedidos cancelados o en tránsito. Se tratan con COALESCE en la Fase 2.

### Distribución de estados de pedido
| Estado | Cantidad | % |
|---|---|---|
| delivered | 96.478 | 97.02% |
| shipped | 1.107 | 1.11% |
| canceled | 625 | 0.63% |
| unavailable | 609 | 0.61% |
| otros | 622 | 0.62% |

### NULLs en reviews
| Campo | NULLs | % |
|---|---|---|
| `review_comment_title` | 87.656 | 88% |
| `review_comment_message` | 58.247 | 59% |

> **Decisión tomada:** La mayoría de clientes solo pone puntuación sin
> escribir comentario. Los NULLs se reemplazan por 'Sin comentario'
> en la Fase 2 — es una decisión de presentación, no una corrección de error.

### Precios en order_items
- Sin nulos ni precios inválidos
- Rango válido: $0.85 — $6.735
- Precio promedio: $120.65

---

## Fase 2 · Limpieza

Las 3 tablas clean fueron verificadas post-limpieza:

| Tabla | Filas | Resultado |
|---|---|---|
| `orders_clean` | 99.441 | 0 NULLs en fechas |
| `reviews_clean` | 99.224 | NULLs reemplazados por 'Sin comentario' |
| `customers_clean` | 99.441 | 0 NULLs, ciudades normalizadas |

---

## Fase 3 · Análisis Avanzado

### Tendencia MoM
![Tendencia MoM](../assets/tendencia_mom.png)

Crecimiento sostenido durante 2017 con pico en noviembre (+53% respecto
a octubre) explicado por Black Friday. En 2018 el negocio se estabilizó
en torno a $1M mensual, lo que indica madurez operativa.

> **Nota:** Los datos anteriores a febrero 2017 son incompletos y se
> excluyen del análisis de tendencia.

### Segmentación RFM
![Segmentación RFM](../assets/segmentacion_rfm.png)

| Segmento | Clientes | Ticket Promedio | Revenue Total |
|---|---|---|---|
| Platinum | 23.340 | $354.22 | $8.267.417 |
| Gold | 23.340 | $117.73 | $2.747.907 |
| Silver | 23.339 | $65.43 | $1.527.021 |
| Bronze | 23.339 | $29.10 | $679.152 |

El 25% de clientes Platinum genera el **62% del revenue total**.
Principio de Pareto aplicado a e-commerce.

### Logística por Estado
![Logística por Estado](../assets/logistica_estados.png)

| Rank | Estado | Días promedio |
|---|---|---|
| 1° más rápido | SP | 8.7 días |
| 2° más rápido | MG | 11.9 días |
| 1° más lento | RR | 29.3 días |
| 2° más lento | AP | 27.2 días |

Brecha de 3x entre el estado más rápido (SP) y el más lento (RR).
La infraestructura logística del norte del país es un cuello de botella claro.