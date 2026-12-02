# =============================================================================
# R/encuesta.R · Vista de la encuesta para tablets (lo que ve el estudiante)
# Recorrido: Inicio -> Evaluación -> Interés -> Contacto -> Confirmación
# Esta vista NUNCA lee ni muestra respuestas guardadas.
# =============================================================================

# Escala 1..7 como botones grandes. El texto de la pregunta es la etiqueta real
# del grupo (label), así los lectores de pantalla anuncian la pregunta junto
# con cada opción 1..7 (revisión de accesibilidad).
pregunta_escala <- function(p) {
  tags$fieldset(class = "pregunta escala",
    radioButtons(p$id, label = p$texto, inline = TRUE, selected = character(0),
                 choices = as.character(seq(p$escala_min, p$escala_max))),
    div(class = "escala-etiquetas", `aria-hidden` = "true",
        span(p$etiqueta_min), span(p$etiqueta_max)))
}

# Opciones del colegio: "Nombre (Comuna)", con "Otro" siempre primero
opciones_colegio <- function(colegios) {
  etiqueta <- ifelse(colegios$rbd == "0", colegios$colegio,
                     paste0(colegios$colegio, " (", colegios$comuna, ")"))
  setNames(colegios$rbd, etiqueta)
}

# - Avisa en el servidor cuando la persona sale de un campo de texto (blur).
# - En el buscador de colegios, si lo escrito no coincide con ninguno, muestra
#   "Sin coincidencias" (la lista de selectize desaparece sin explicar).
js_salir_de_campo <- "
$(document).on('blur', '#email, #telefono', function() {
  Shiny.setInputValue(this.id + '_salio', Date.now());
});
$(document).on('input keyup', '.colegio-selector .selectize-input input', function() {
  var campo = this;
  setTimeout(function() {
    var sel = $('#rbd_manual')[0];
    var texto = campo.value.trim();
    var hay = sel && sel.selectize ? Object.keys(sel.selectize.currentResults ?
              sel.selectize.currentResults.items : {}).length > 0 : true;
    $('#sin_coincidencias').toggle(texto.length > 0 && !hay);
  }, 50);
});
$(document).on('blur', '.colegio-selector .selectize-input input', function() {
  setTimeout(function() { $('#sin_coincidencias').hide(); }, 200);
});"

encuesta_ui <- function(catalogos, actividad) {
  preguntas <- catalogos$preguntas
  page_fillable(
    title = "Encuesta charlas · Admisión UAysén",
    theme = bs_theme(version = 5, base_font = font_collection("system-ui", "sans-serif"),
                     primary = "#00566B", "font-size-base" = "1.25rem"),
    shinyjs::useShinyjs(),
    tags$head(tags$link(rel = "stylesheet", href = "tablet.css"),
              # (bslib ya define el viewport sin maximum-scale: se puede hacer zoom)
              tags$script(HTML(js_salir_de_campo))),
    div(class = "encuesta",
      div(class = "encabezado", "Universidad de Aysén · Admisión"),
      tabsetPanel(id = "paso", type = "hidden",

        # 1. Inicio -----------------------------------------------------------
        tabPanelBody("inicio",
          h1("¡Gracias por venir a la charla!"),
          p("Responder te tomará unos 2 minutos. Tus respuestas nos ayudan",
            "a mejorar las charlas."),
          if (is.null(actividad$rbd)) {
            div(class = "colegio-selector",
              selectizeInput("rbd_manual", "Colegio de la actividad",
                choices = c("Escribe o elige el colegio" = "",
                            opciones_colegio(catalogos$colegios)),
                options = list(placeholder = "Escribe o elige el colegio")),
              div(id = "sin_coincidencias", class = "aviso-campo", role = "status",
                  style = "display:none;",
                  "Sin coincidencias. Revisa cómo lo escribiste o borra y elige",
                  "«Otro establecimiento / actividad abierta», que está al inicio de la lista."))
          } else {
            p(class = "actividad", strong("Colegio: "), actividad$colegio,
              br(), strong("Fecha: "), format(actividad$fecha, "%d-%m-%Y"))
          },
          radioButtons("curso", "¿En qué curso estás?", selected = character(0),
                       choices = catalogos$cursos$curso),
          uiOutput("error_inicio"),
          actionButton("btn_comenzar", "Comenzar", class = "btn-primary btn-grande")
        ),

        # 2. Evaluación -------------------------------------------------------
        tabPanelBody("evaluacion",
          h2("Evaluación de la charla"),
          p(class = "ayuda", "1 es la nota más baja y 7 la más alta."),
          lapply(seq_len(nrow(preguntas)), function(i) pregunta_escala(preguntas[i])),
          uiOutput("error_evaluacion"),
          div(class = "botonera",
              actionButton("atras_eval", "Atrás", class = "btn-outline-secondary btn-grande"),
              actionButton("btn_eval", "Siguiente", class = "btn-primary btn-grande"))
        ),

        # 3. Interés en carreras ---------------------------------------------
        tabPanelBody("interes",
          h2("Carreras"),
          radioButtons("interes_carrera",
                       "¿Te interesa alguna carrera de la Universidad de Aysén?",
                       choices = c("Sí", "No"), selected = character(0), inline = TRUE),
          conditionalPanel("input.interes_carrera == 'Sí'",
            div(class = "lista-carreras",
                checkboxGroupInput("carreras", "¿Cuáles? Puedes marcar varias.",
                                   choices = catalogos$carreras$carrera))),
          uiOutput("error_interes"),
          div(class = "botonera",
              actionButton("atras_interes", "Atrás", class = "btn-outline-secondary btn-grande"),
              actionButton("btn_interes", "Siguiente", class = "btn-primary btn-grande"))
        ),

        # 4. Contacto y autorización -----------------------------------------
        tabPanelBody("contacto",
          h2("Contacto"),
          radioButtons("quiere_contacto",
                       "¿Te interesa que Admisión te contacte?",
                       choices = c("Sí", "No", "Tal vez"), selected = character(0),
                       inline = TRUE),
          conditionalPanel(
            if (TAL_VEZ_PIDE_CONTACTO) "input.quiere_contacto != 'No'"
            else "input.quiere_contacto == 'Sí'",
            p(class = "ayuda", strong("Ingresa un correo o un celular: basta con uno.")),
            textInput("nombre", "Nombre", placeholder = "Tu nombre"),
            textInput("email", "Correo electrónico", placeholder = "nombre@correo.cl"),
            uiOutput("aviso_email"),
            textInput("telefono", "Celular", placeholder = "9 1234 5678"),
            uiOutput("aviso_telefono"),
            div(class = "autorizacion", p(TEXTO_AUTORIZACION),
                checkboxInput("autoriza", "Sí, autorizo", value = FALSE))
          ),
          uiOutput("error_contacto"),
          div(class = "botonera",
              actionButton("atras_contacto", "Atrás", class = "btn-outline-secondary btn-grande"),
              actionButton("btn_enviar", "Enviar respuestas", class = "btn-success btn-grande"))
        ),

        # 5. Confirmación -----------------------------------------------------
        tabPanelBody("final",
          uiOutput("estado_envio"),
          actionButton("btn_nueva", "Nueva encuesta", class = "btn-primary btn-grande")
        )
      ),
      div(class = "pie", actionLink("ver_acerca", "Acerca de esta encuesta"))
    )
  )
}

# ---- Validaciones (funciones puras, se prueban en pruebas/pruebas_basicas.R) --
email_valido <- function(x) grepl("^[^@\\s]+@[^@\\s]+\\.[A-Za-z]{2,}$", trimws(x), perl = TRUE)

# Celular chileno: 9 dígitos que empiezan con 9, con o sin +56; se ignoran
# espacios y guiones. Se rechazan números con todos los dígitos iguales.
normalizar_telefono <- function(x) {
  d <- gsub("[^0-9]", "", x)
  d <- sub("^56", "", d)
  if (!grepl("^9[0-9]{8}$", d) || grepl("^9(\\d)\\1{7}$", d)) return(NA_character_)
  paste0("+56", d)
}
telefono_valido <- function(x) !is.na(normalizar_telefono(x))

MSJ_EMAIL    <- "Revisa el correo: debe tener la forma nombre@correo.cl."
MSJ_TELEFONO <- "Escribe un celular de 9 dígitos que empiece con 9, por ejemplo 9 1234 5678."

pide_contacto <- function(quiere)
  identical(quiere, "Sí") || (identical(quiere, "Tal vez") && TAL_VEZ_PIDE_CONTACTO)

validar_contacto <- function(quiere, nombre, email, telefono, autoriza) {
  if (is.null(quiere) || quiere == "") return("Elige Sí, No o Tal vez.")
  if (!pide_contacto(quiere)) return(NULL)
  if (trimws(nombre) == "") return("Escribe tu nombre.")
  if (trimws(email) == "" && trimws(telefono) == "")
    return("Ingresa un correo o un celular (basta con uno).")
  if (trimws(email) != "" && !email_valido(email)) return(MSJ_EMAIL)
  if (trimws(telefono) != "" && !telefono_valido(telefono)) return(MSJ_TELEFONO)
  if (!isTRUE(autoriza)) return("Para que te contactemos, marca la autorización.")
  NULL
}

# Lo que se guarda de contacto. Con "No" o "Tal vez" se descarta todo lo escrito.
contacto_a_guardar <- function(quiere, nombre, email, telefono, autoriza) {
  if (!pide_contacto(quiere))
    return(list(nombre = "", email = "", telefono = "", autoriza_contacto = "No",
                version_autorizacion = ""))
  tel <- if (trimws(telefono) == "") "" else normalizar_telefono(telefono)
  list(nombre = trimws(nombre), email = tolower(trimws(email)),
       telefono = ifelse(is.na(tel), "", tel),
       autoriza_contacto = if (isTRUE(autoriza)) "Sí" else "No",
       version_autorizacion = VERSION_AUTORIZACION)
}

# Mensaje de evaluación: nombra las preguntas que faltan
mensaje_evaluacion <- function(preguntas, valores) {
  faltan <- preguntas$texto[vapply(valores, is.null, logical(1))]
  if (length(faltan) == 0) return(NULL)
  if (length(faltan) == 1) return(paste0("Falta responder: ", faltan))
  paste0("Faltan ", length(faltan), " preguntas: ", paste(faltan, collapse = " "))
}

# ---- Servidor de la encuesta ----------------------------------------------
encuesta_server <- function(input, output, session, catalogos, actividad) {
  id_envio <- reactiveVal(NULL)
  estado   <- reactiveVal("pendiente")   # pendiente / guardado
  errores  <- reactiveValues()
  salio    <- reactiveValues(email = FALSE, telefono = FALSE)

  ir <- function(paso) {
    updateTabsetPanel(session, "paso", selected = paso)
    shinyjs::runjs("window.scrollTo(0,0);")
  }

  # Error actual de cada pantalla, calculado a partir de lo que hay en pantalla
  msg_inicio <- reactive({
    if (is.null(actividad$rbd) && (is.null(input$rbd_manual) || input$rbd_manual == ""))
      return("Elige el colegio de la actividad.")
    if (is.null(input$curso)) return("Elige tu curso.")
    NULL
  })
  msg_evaluacion <- reactive(mensaje_evaluacion(
    catalogos$preguntas, lapply(catalogos$preguntas$id, function(id) input[[id]])))
  msg_interes <- reactive({
    if (is.null(input$interes_carrera)) return("Elige Sí o No.")
    if (input$interes_carrera == "Sí" && length(input$carreras) == 0)
      return("Marca al menos una carrera, o responde No.")
    NULL
  })
  msg_contacto <- reactive(validar_contacto(input$quiere_contacto, input$nombre,
                                            input$email, input$telefono, input$autoriza))
  mensajes <- list(inicio = msg_inicio, evaluacion = msg_evaluacion,
                   interes = msg_interes, contacto = msg_contacto)

  for (p in names(mensajes)) local({
    paso <- p
    output[[paste0("error_", paso)]] <- renderUI({
      if (!is.null(errores[[paso]])) div(class = "alerta", role = "alert", errores[[paso]])
    })
    # Una alerta ya visible se actualiza sola: desaparece cuando la respuesta
    # pasa a ser válida, o cambia para nombrar lo que todavía falta.
    observe({
      actual <- mensajes[[paso]]()
      if (!is.null(isolate(errores[[paso]]))) errores[[paso]] <- actual
    })
  })

  # Avanza si la pantalla está completa; si no, muestra la alerta
  intentar <- function(paso, siguiente) {
    msg <- mensajes[[paso]]()
    errores[[paso]] <- msg
    if (is.null(msg)) { if (is.function(siguiente)) siguiente() else ir(siguiente) }
  }

  colegio_actual <- reactive({
    if (!is.null(actividad$rbd)) return(actividad)
    req(input$rbd_manual)
    fila <- catalogos$colegios[rbd == input$rbd_manual]
    list(rbd = fila$rbd, colegio = fila$colegio, comuna = fila$comuna, fecha = hoy_chile())
  })

  observeEvent(input$btn_comenzar, intentar("inicio", function() {
    if (is.null(id_envio())) id_envio(uuid::UUIDgenerate())
    ir("evaluacion")
  }))
  observeEvent(input$btn_eval,    intentar("evaluacion", "interes"))
  observeEvent(input$btn_interes, intentar("interes", "contacto"))
  observeEvent(input$atras_eval,     ir("inicio"))
  observeEvent(input$atras_interes,  ir("evaluacion"))
  observeEvent(input$atras_contacto, ir("interes"))

  # Al dejar "Sí", se borran nombre, correo, celular y autorización.
  # Si vuelve a "Sí", tiene que escribirlos y autorizar de nuevo.
  observeEvent(input$quiere_contacto, {
    if (!pide_contacto(input$quiere_contacto)) {
      updateTextInput(session, "nombre", value = "")
      updateTextInput(session, "email", value = "")
      updateTextInput(session, "telefono", value = "")
      updateCheckboxInput(session, "autoriza", value = FALSE)
      salio$email <- FALSE; salio$telefono <- FALSE
    }
  }, ignoreInit = TRUE)

  # Aviso de formato al salir de cada campo (y se quita al corregirlo)
  observeEvent(input$email_salio,    salio$email <- TRUE)
  observeEvent(input$telefono_salio, salio$telefono <- TRUE)
  output$aviso_email <- renderUI({
    x <- input$email
    if (salio$email && !is.null(x) && trimws(x) != "" && !email_valido(x))
      div(class = "aviso-campo", role = "alert", MSJ_EMAIL)
  })
  output$aviso_telefono <- renderUI({
    x <- input$telefono
    if (salio$telefono && !is.null(x) && trimws(x) != "" && !telefono_valido(x))
      div(class = "aviso-campo", role = "alert", MSJ_TELEFONO)
  })

  # Arma la fila a guardar a partir de lo que hay en pantalla
  armar_respuesta <- function() {
    act <- colegio_actual()
    carreras <- if (identical(input$interes_carrera, "Sí")) input$carreras else character(0)
    c(list(
      id_envio = id_envio(),
      fecha_hora_envio = format(Sys.time(), "%Y-%m-%d %H:%M:%S", tz = "America/Santiago"),
      fecha_actividad = format(act$fecha), rbd = act$rbd, colegio = act$colegio,
      comuna = act$comuna, curso = input$curso,
      eval_relator = input$eval_relator, eval_claridad = input$eval_claridad,
      eval_apoyos = input$eval_apoyos,
      interes_carrera = input$interes_carrera,
      carreras = paste(carreras, collapse = "; "), n_carreras = length(carreras),
      quiere_contacto = input$quiere_contacto,
      version_app = APP_VERSION),
      contacto_a_guardar(input$quiere_contacto, input$nombre, input$email,
                         input$telefono, input$autoriza))
  }

  observeEvent(input$btn_enviar, intentar("contacto", function() {
    shinyjs::disable("btn_enviar")
    on.exit(shinyjs::enable("btn_enviar"))
    resultado <- tryCatch(
      withProgress(message = "Guardando tus respuestas…", value = 0.5,
                   guardar_respuesta(armar_respuesta())),
      error = function(e) { message("Error al guardar: ", conditionMessage(e)); "error" })
    if (resultado == "error") {
      errores$contacto <- paste("No se pudo guardar. Revisa la conexión a internet",
                                "y toca Enviar otra vez: no se duplicará.")
      return()
    }
    estado("guardado"); ir("final")
  }))

  output$estado_envio <- renderUI({
    if (estado() == "guardado") div(class = "confirmacion", role = "status",
      h1("¡Listo! Tus respuestas quedaron guardadas."),
      p("Gracias por participar. Entrega la tablet a la siguiente persona."))
  })

  # Limpia SOLO las respuestas del estudiante. El colegio de la actividad se
  # mantiene, porque la tablet sigue en la misma charla.
  reiniciar <- function() {
    for (id in c("curso", catalogos$preguntas$id, "interes_carrera", "quiere_contacto"))
      updateRadioButtons(session, id, selected = character(0))
    updateCheckboxGroupInput(session, "carreras", selected = character(0))
    for (id in c("nombre", "email", "telefono")) updateTextInput(session, id, value = "")
    updateCheckboxInput(session, "autoriza", value = FALSE)
    for (p in names(mensajes)) errores[[p]] <- NULL
    salio$email <- FALSE; salio$telefono <- FALSE
    id_envio(NULL); estado("pendiente"); ir("inicio")
  }
  observeEvent(input$btn_nueva, reiniciar())

  # Vuelve solo al inicio tras unos segundos en la confirmación
  # (solo si nadie empezó otra encuesta mientras tanto)
  observeEvent(estado(), {
    if (estado() != "guardado") return()
    id_terminado <- id_envio()
    shinyjs::delay(SEGUNDOS_REINICIO * 1000, {
      if (identical(isolate(estado()), "guardado") &&
          identical(isolate(id_envio()), id_terminado)) reiniciar()
    })
  })

  observeEvent(input$ver_acerca, showModal(modalDialog(
    title = "Acerca de esta encuesta", easyClose = TRUE, footer = modalButton("Cerrar"),
    p("Encuesta de la Unidad de Admisión de la Universidad de Aysén para evaluar",
      "las charlas en colegios y conocer el interés por sus carreras."),
    p("Tus datos de contacto solo se usan si marcas la autorización, y solo los",
      "ve el equipo de Admisión."))))
}
