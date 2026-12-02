# Cambios

## Versión 0.2.0 (2 de diciembre de 2026) · Correcciones de la revisión de Calidad

Origen: "Revisión de aplicación" (tabla de hallazgos A1–A5) y "Revisión encuesta de charlas
Admisión UAysén" del 1 de diciembre (puntos 1–14). Verificado con `pruebas/pruebas_basicas.R`
(33 pruebas OK) y un recorrido en navegador a 800 px (tablet vertical) y 1366×768.

| N° | Hallazgo | Corrección | Archivo |
|---|---|---|---|
| A1 | Al pasar de «Sí» a «No» y volver, reaparecían nombre, correo, celular y autorización | Al dejar «Sí» se borran los campos y la autorización; «No» y «Tal vez» nunca guardan datos de contacto (`contacto_a_guardar()`, con prueba) | R/encuesta.R |
| A2 | Las alertas seguían visibles con la respuesta ya válida | Toda alerta visible se recalcula sola: desaparece al corregir y, en Evaluación, nombra la pregunta que falta | R/encuesta.R |
| A3 | Correo y teléfono inválidos sin aviso al salir del campo; no se aclaraba que basta uno | Aviso al salir de cada campo; texto «Ingresa un correo o un celular: basta con uno» antes de los campos | R/encuesta.R |
| A4 | Los grupos 1–7 no tenían nombre accesible | La pregunta es la etiqueta real del grupo (`radiogroup` con nombre) dentro de un `fieldset` | R/encuesta.R |
| A5 / 10 | Búsqueda sin coincidencias sin explicación; nombres de colegios mal escritos; lista ordenada por comuna | Mensaje «Sin coincidencias…»; «Otro establecimiento» primero; nombres con tildes, ñ y siglas (`nombre_propio()`), ordenados por nombre y mostrados con su comuna; misma letra que el resto | 01_preparar_catalogos.R, R/encuesta.R, www/tablet.css |
| 1 | El colegio elegido se borraba con «Nueva encuesta» y al reiniciarse sola | El reinicio limpia solo las respuestas del estudiante; el colegio se mantiene | R/encuesta.R |
| 2 | Gráficos y tabla de Resultados aplastados | La página de resultados crece hacia abajo; gráficos de 400 px y tablas con su alto real | R/resultados.R |
| 3 | `fecha=27-11-2026` en el enlace se leía como año 27 y esa respuesta no salía en Resultados | El enlace acepta 2026-11-27, 27-11-2026 y 27/11/2026; fechas imposibles usan la de hoy; en Resultados una fecha imposible queda sin fecha pero se cuenta | R/fechas.R, R/resultados.R |
| 4 | El círculo se salía de la caja | Rediseño de las opciones: el círculo queda dentro | www/tablet.css |
| 5 | En tablet vertical el 7 bajaba a otra línea | Las 7 notas en una grilla fija de una fila | www/tablet.css |
| 6 | Solo respondía el centro de cada opción | Toda la caja es el `label`, responde en cualquier punto | www/tablet.css |
| 7 | El teléfono aceptaba «1 2 3 4 5», «00000000» | Solo celulares chilenos (9 dígitos que empiezan con 9, con o sin +56), sin dígitos todos iguales; se guarda como +569… | R/encuesta.R |
| 8 | Carreras en una columna angosta | Shiny limitaba los controles a 300 px; ahora usan todo el ancho y las carreras van en 2 columnas | www/tablet.css |
| 9 | Energías Renovables fuera de orden | Orden alfabético sin distinguir mayúsculas ni tildes | 01_preparar_catalogos.R |
| 11 | Eje de menciones con decimales y punto | Eje solo con enteros y coma decimal | R/resultados.R |
| 12 | Mensaje sin datos no calzaba con el filtro | El mensaje nombra el filtro que dejó la vista vacía (ej. «Nadie marcó «Agronomía»…») | R/resultados.R |
| 13 | Espacio antes del punto en Acerca de | Corregido | R/resultados.R |
| 14 | `maximum-scale=1` bloqueaba el zoom | Eliminado | R/encuesta.R |
| — | La pantalla de acceso mostraba la clave de prueba | Ya no la muestra (sigue documentada en el README) | R/resultados.R |

Pendiente fuera del código: borrar de la planilla las 2 respuestas de prueba de la revisión
(Liceo Melinka "PRUEBA REVISION" y Liceo Manihuales con año 27).

## Versión 0.1.0 (25 de noviembre de 2026)
Prototipo inicial: encuesta para tablets, resultados con clave, Excel y Acerca de.
