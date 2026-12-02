# =============================================================================
# pruebas/pruebas_basicas.R · Pruebas rápidas sin abrir la app
# Correr desde el proyecto:  source("pruebas/pruebas_basicas.R")
# Usa un archivo de respuestas temporal: no toca las respuestas reales.
# =============================================================================
library(data.table); library(shiny)
source("R/config.R"); source("R/fechas.R"); source("R/almacenamiento.R")
source("R/encuesta.R")

BACKEND    <- "local"
RUTA_LOCAL <- tempfile(fileext = ".csv")

fallas <- 0
ok <- function(cond, txt) {
  if (!isTRUE(cond)) fallas <<- fallas + 1
  cat(if (isTRUE(cond)) "OK   " else "FALLA", txt, "\n")
}

# 1. Catálogos
car <- fread("data/carreras.csv", sep = ",", encoding = "UTF-8")
ok("Tecnología Médica" %in% car$carrera, "Tecnología Médica está en el catálogo")
ok(!"Pedagogía en Inglés" %in% car$carrera, "Pedagogía en Inglés no está")
ok(which(car$carrera == "Ingeniería Civil en Energías Renovables") <
     which(car$carrera == "Ingeniería Civil Industrial"), "carreras en orden alfabético")
col <- fread("data/colegios.csv", sep = ",", encoding = "UTF-8", colClasses = "character")
ok(col$rbd[1] == "0", "«Otro establecimiento» va primero")
ok(!any(grepl("`", col$colegio)), "sin comillas invertidas en los nombres")
ok("Liceo Mañihuales" %in% col$colegio, "Mañihuales con ñ")
ok("O'Higgins" %in% col$comuna, "comuna O'Higgins bien escrita")

# 2. Guardado sin duplicar
r <- list(id_envio = "prueba-1", curso = "4° medio", carreras = "Derecho; Psicología")
ok(guardar_respuesta(r) == "guardado",   "primer envío se guarda")
ok(guardar_respuesta(r) == "ya_existia", "reintento con el mismo id no duplica")
ok(nrow(leer_respuestas()) == 1,         "hay una sola fila")
ok(identical(names(leer_respuestas()), COLUMNAS_RESPUESTAS), "columnas en el orden acordado")

# 3. Validaciones de contacto
ok(is.null(validar_contacto("No", "", "", "", FALSE)),            "No: no pide datos")
ok(!is.null(validar_contacto("Sí", "", "a@b.cl", "", TRUE)),      "Sí sin nombre: error")
ok(!is.null(validar_contacto("Sí", "Ana", "", "", TRUE)),         "Sí sin correo ni celular: error")
ok(!is.null(validar_contacto("Sí", "Ana", "sin-arroba", "", TRUE)), "correo sin arroba: error")
ok(!is.null(validar_contacto("Sí", "Ana", "a@b.cl", "", FALSE)),  "sin autorización: error")
ok(is.null(validar_contacto("Sí", "Ana", "", "+56 9 1234 5678", TRUE)), "celular con +56: ok")
ok(is.null(validar_contacto("Sí", "Ana", "", "9 1234 5678", TRUE)), "celular de 9 dígitos: ok")
for (malo in c("1 2 3 4 5", "00000000", "1234 5678", "abc", "999999999"))
  ok(!telefono_valido(malo), paste0("celular inválido rechazado: «", malo, "»"))
ok(identical(normalizar_telefono("9 1234-5678"), "+56912345678"), "celular se guarda como +569…")

# 4. "No" y "Tal vez" descartan lo escrito en contacto
for (q in c("No", "Tal vez")) {
  g <- contacto_a_guardar(q, "Ana", "a@b.cl", "912345678", TRUE)
  ok(g$nombre == "" && g$email == "" && g$telefono == "" && g$autoriza_contacto == "No",
     paste0("«", q, "» no guarda datos de contacto"))
}
g <- contacto_a_guardar("Sí", " Ana ", "A@B.CL", "9 1234 5678", TRUE)
ok(g$email == "a@b.cl" && g$telefono == "+56912345678" && g$autoriza_contacto == "Sí",
   "«Sí» guarda los datos limpios")

# 5. Mensaje de evaluación nombra la pregunta que falta
pr <- fread("data/preguntas.csv", sep = ",", encoding = "UTF-8")
m <- mensaje_evaluacion(pr, list("7", NULL, "5"))
ok(grepl(pr$texto[2], m, fixed = TRUE), "nombra la pregunta sin responder")
ok(is.null(mensaje_evaluacion(pr, list("7", "6", "5"))), "sin alerta con las 3 respondidas")

# 6. Fecha del enlace
ok(leer_fecha_enlace("2026-11-27") == as.Date("2026-11-27"), "fecha 2026-11-27")
ok(leer_fecha_enlace("27-11-2026") == as.Date("2026-11-27"), "fecha 27-11-2026 (antes daba año 27)")
ok(leer_fecha_enlace("27/11/2026") == as.Date("2026-11-27"), "fecha 27/11/2026")
ok(leer_fecha_enlace("20-11-27") == hoy_chile(), "fecha inválida usa la de hoy")

cat("\n", if (fallas == 0) "Todas las pruebas OK" else paste(fallas, "pruebas fallaron"), "\n")
