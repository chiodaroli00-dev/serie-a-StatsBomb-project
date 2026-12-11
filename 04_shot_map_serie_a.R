library(tidyverse)
library(tidyverse)

tiri_sa <- readRDS("data/tiri_serie_a_clean.rds")

# Funzione per disegnare un campo StatsBomb (120x80) ruotato in verticale
# Con porta d'attacco in alto (y = 120) e area visibile da y = 78 a y = 122
layer_campo_verticale <- function(colore_linee = "#7d8f82", colore_erba = "#f8faf8") {
  
  # Angolo per il dischetto/arco dell'area di rigore (raggio 10 yard = 10 unità StatsBomb)
  theta <- seq(-pi, pi, length.out = 200)
  # Arco esterno all'area (y = 108, x = 40) solo per la parte che sporge fuori dalla linea y = 102
  arco_df <- tibble(
    x = 40 + 10 * cos(theta),
    y = 108 + 10 * sin(theta)
  ) %>%
    filter(y <= 102)
  
  list(
    # Sfondo campo
    annotate("rect", xmin = -2, xmax = 82, ymin = 78, ymax = 122,
             fill = colore_erba, colour = NA),
    # Linea di fondo (porta in alto a y = 120)
    annotate("segment", x = 0, xend = 80, y = 120, yend = 120,
             colour = colore_linee, linewidth = 0.7),
    # Linee laterali
    annotate("segment", x = 0, xend = 0, y = 78, yend = 120,
             colour = colore_linee, linewidth = 0.7),
    annotate("segment", x = 80, xend = 80, y = 78, yend = 120,
             colour = colore_linee, linewidth = 0.7),
    # Area di rigore (lunghezza 18 -> da y = 102 a 120; larghezza 44 -> da x = 18 a 62)
    annotate("rect", xmin = 18, xmax = 62, ymin = 102, ymax = 120,
             fill = NA, colour = colore_linee, linewidth = 0.65),
    # Area piccola (lunghezza 6 -> da y = 114 a 120; larghezza 20 -> da x = 30 a 50)
    annotate("rect", xmin = 30, xmax = 50, ymin = 114, ymax = 120,
             fill = NA, colour = colore_linee, linewidth = 0.65),
    # Porta (larghezza 8 -> da x = 36 a 44; profondita' 2.4 -> da y = 120 a 122.4)
    annotate("rect", xmin = 36, xmax = 44, ymin = 120, ymax = 122.4,
             fill = "#e9ecef", colour = "#343a40", linewidth = 0.8),
    # Punto del rigore (a 12 unita' dalla linea di fondo -> y = 108, x = 40)
    annotate("point", x = 40, y = 108, colour = colore_linee, size = 1.6),
    # Lunetta dell'area di rigore
    geom_path(data = arco_df, aes(x = x, y = y),
              colour = colore_linee, linewidth = 0.65, inherit.aes = FALSE)
  )
}

shot_map_squadra <- function(dataset, nome_squadra, salva_png = FALSE, cartella_out = "output") {
  
  df_filtrato <- dataset %>%
    filter(
      team.name == nome_squadra,
      !is.na(location.x),
      !is.na(location.y),
      !is.na(shot.statsbomb_xg)
    ) %>%
    mutate(
      # Rotazione coerente con la porta in alto (y = 120):
      # location.x va da 0 a 120 (120 = linea di fondo attaccata)
      # location.y va da 0 a 80 (0 = sinistra, 80 = destra guardando la porta in alto)
      x_plot = location.y,
      y_plot = location.x,
      esito = if_else(is_goal == 1, "Gol", "Non gol")
    )
  
  if (nrow(df_filtrato) == 0) {
    stop(paste0("Nessun tiro trovato per '", nome_squadra, "'."))
  }
  
  n_tiri   <- nrow(df_filtrato)
  n_gol    <- sum(df_filtrato$is_goal, na.rm = TRUE)
  tot_npxg <- round(sum(df_filtrato$shot.statsbomb_xg, na.rm = TRUE), 2)
  media_xg <- round(mean(df_filtrato$shot.statsbomb_xg, na.rm = TRUE), 3)
  
  grafico <- ggplot() +
    layer_campo_verticale() +
    # Prima i non-gol (piu' discreti), poi i gol sopra così non vengono coperti
    geom_point(
      data = df_filtrato %>% filter(is_goal == 0),
      aes(x = x_plot, y = y_plot, size = shot.statsbomb_xg),
      shape = 21,
      fill = "#dee2e6",
      colour = "#495057",
      alpha = 0.65,
      stroke = 0.6
    ) +
    geom_point(
      data = df_filtrato %>% filter(is_goal == 1),
      aes(x = x_plot, y = y_plot, size = shot.statsbomb_xg),
      shape = 21,
      fill = "#e63946",
      colour = "#6a040f",
      alpha = 0.9,
      stroke = 0.8
    ) +
    # Aggiungiamo una legenda pulita per Gol / Non gol con punti finti
    annotate("point", x = -999, y = -999) +
    coord_fixed(ratio = 1, xlim = c(-1, 81), ylim = c(82, 123.5)) +
    scale_size_continuous(
      name = "npxG",
      range = c(1.5, 6.2),
      breaks = c(0.05, 0.15, 0.30, 0.50),
      limits = c(0, max(0.55, max(df_filtrato$shot.statsbomb_xg, na.rm = TRUE)))
    ) +
    theme_void() +
    theme(
      plot.background = element_rect(fill = "white", colour = NA),
      panel.background = element_rect(fill = "white", colour = NA),
      plot.title = element_text(size = 15, face = "bold", hjust = 0, margin = margin(b = 4)),
      plot.subtitle = element_text(size = 10, colour = "#333333", hjust = 0, margin = margin(b = 10)),
      plot.caption = element_text(size = 8.5, colour = "#666666", hjust = 0, margin = margin(t = 8)),
      legend.position = "right",
      legend.title = element_text(size = 9.5, face = "bold"),
      legend.text = element_text(size = 8.5),
      plot.margin = margin(12, 14, 12, 14)
    ) +
    labs(
      title = paste("Shot Map —", nome_squadra),
      subtitle = paste0(
        "Serie A (esclusi rigori) | Tiri: ", n_tiri,
        " | Gol: ", n_gol,
        " | npxG: ", tot_npxg,
        " | Media xG/tiro: ", media_xg,
        "   •   Rosso = Gol | Grigio = Non gol"
      ),
      caption = "Dati: StatsBomb Open Data | Dimensione proporzionale a npxG"
    )
  
  if (isTRUE(salva_png)) {
    dir.create(cartella_out, showWarnings = FALSE, recursive = TRUE)
    nome_file <- gsub("[^A-Za-z0-9_-]", "_", tolower(nome_squadra))
    percorso_file <- file.path(cartella_out, paste0("shot_map_", nome_file, ".png"))
    ggsave(filename = percorso_file, plot = grafico, width = 7.5, height = 7, dpi = 300)
    cat("Salvato in:", percorso_file, "\n")
  }
  
  return(grafico)
}

# Prova subito con la Juventus
shot_map_squadra(tiri_sa, "Inter Milan", salva_png = TRUE)

