# =============================================================================
# R/fechas.R · Fechas: hoy en Chile y lectura de la fecha que viene en el enlace
# =============================================================================

# Fecha de hoy en Chile (el servidor de Connect Cloud está en hora UTC)
hoy_chile <- function() as.Date(format(Sys.time(), "%Y-%m-%d", tz = "America/Santiago"))

# Acepta la fecha del enlace como 2026-11-27, 27-11-2026 o 27/11/2026.
# Si no es una fecha válida entre 2020 y 2100, usa la fecha de hoy.
leer_fecha_enlace <- function(x) {
  if (is.null(x) || !nzchar(x)) return(hoy_chile())
  for (formato in c("%Y-%m-%d", "%d-%m-%Y", "%d/%m/%Y")) {
    f <- as.Date(x, format = formato)
    if (!is.na(f) && grepl("^\\d{4}$|^\\d{1,2}[-/]\\d{1,2}[-/]\\d{4}$|^\\d{4}-\\d{1,2}-\\d{1,2}$", x) &&
        as.integer(format(f, "%Y")) %in% 2020:2100) return(f)
  }
  hoy_chile()
}
