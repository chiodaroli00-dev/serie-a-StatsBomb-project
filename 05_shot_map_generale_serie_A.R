library(tidyverse)
library(ggrepel) # Se non ce l'hai: install.packages("ggrepel")

# 1. Carica i tiri puliti della Serie A
tiri_sa <- readRDS("data/tiri_serie_a_clean.rds")

# 2. Calcola npxG creati, tiri e gol non da rigore per squadra
creati_sq <- tiri_sa %>%
  group_by(team.name) %>%
  summarise(
    tiri_fatti = n(),
    np_gol_fatti = sum(is_goal, na.rm = TRUE),
    npxG_fatti = sum(shot.statsbomb_xg, na.rm = TRUE),
    .groups = "drop"
  )

# 3. Calcola npxG subiti (npxGA) per squadra tramite match_id
# Ogni tiro in una partita e' un tiro subito da tutte le altre squadre di quella partita
squadre_partita <- tiri_sa %>%
  distinct(match_id, team.name)

subiti_sq <- tiri_sa %>%
  select(match_id, tiratore = team.name, shot.statsbomb_xg, is_goal) %>%
  inner_join(squadre_partita, by = "match_id", relationship = "many-to-many") %>%
  filter(team.name != tiratore) %>%
  group_by(team.name) %>%
  summarise(
    tiri_subiti = n(),
    np_gol_subiti = sum(is_goal, na.rm = TRUE),
    npxGA_subiti = sum(shot.statsbomb_xg, na.rm = TRUE),
    .groups = "drop"
  )

# 4. Tabella generale combinata e ordinata per differenziale npxG
tabella_generale <- creati_sq %>%
  left_join(subiti_sq, by = "team.name") %>%
  mutate(
    npxG_fatti = round(npxG_fatti, 2),
    npxGA_subiti = round(npxGA_subiti, 2),
    diff_npxG = round(npxG_fatti - npxGA_subiti, 2),
    diff_gol_attesi = round((np_gol_fatti - np_gol_subiti) - diff_npxG, 2)
  ) %>%
  arrange(desc(diff_npxG))

View(tabella_generale)

# 5. Medie di campionato per tracciare i quadranti
media_fatti  <- mean(tabella_generale$npxG_fatti, na.rm = TRUE)
media_subiti <- mean(tabella_generale$npxGA_subiti, na.rm = TRUE)

# 6. Grafico generale a quattro quadranti (npxG creati vs subiti)
grafico_generale <- ggplot(
  tabella_generale,
  aes(x = npxGA_subiti, y = npxG_fatti)
) +
  # Linee di riferimento sulla media Serie A
  geom_vline(xintercept = media_subiti, linetype = "dashed", colour = "#495057", linewidth = 0.7) +
  geom_hline(yintercept = media_fatti, linetype = "dashed", colour = "#495057", linewidth = 0.7) +
  # Punti delle squadre (dimensione = differenziale netto npxG)
  geom_point(
    aes(size = abs(diff_npxG), fill = diff_npxG >= 0),
    shape = 21,
    colour = "#111827",
    alpha = 0.92,
    stroke = 0.85
  ) +
  # Etichette non sovrapposte con il nome della squadra
  geom_text_repel(
    aes(label = team.name),
    size = 3.3,
    colour = "#111827",
    box.padding = 0.35,
    point.padding = 0.25,
    max.overlaps = Inf,
    seed = 42
  ) +
  scale_fill_manual(
    name = "Saldo npxG (Creati - Subiti)",
    values = c("TRUE" = "#00c853", "FALSE" = "#ff1744"),
    labels = c("TRUE" = "Positivo (> 0)", "FALSE" = "Negativo (< 0)")
  ) +
  scale_size_continuous(
    name = "|Saldo npxG|",
    range = c(3.2, 8.8)
  ) +
  guides(
    fill = guide_legend(
      override.aes = list(size = 7.5, alpha = 1, colour = "#111827", stroke = 0.9)
    ),
    size = guide_legend(
      override.aes = list(fill = "#374151", colour = "#111827", alpha = 0.9)
    )
  ) + 
  theme_minimal(base_size = 11) +
  theme(
    panel.grid.minor = element_blank(),
    plot.title = element_text(size = 15, face = "bold"),
    plot.subtitle = element_text(size = 10, colour = "#374151"),
    plot.caption = element_text(size = 8.5, colour = "#6b7280"),
    legend.position = "right"
  ) +
  labs(
    title = "Serie A — Qualità offensiva vs. concessa (npxG)",
    subtitle = "In alto a sinistra = alta qualità creata e bassa concessa | Tratteggio = media campionato (esclusi rigori)",
    x = "npxG subiti (meno = meglio)",
    y = "npxG creati (più = meglio)",
    caption = "Dati: StatsBomb Open Data"
  )

print(grafico_generale)

# 7. Salva il grafico generale in alta risoluzione
dir.create("output", showWarnings = FALSE)
ggsave(
  filename = "output/serie_a_npxg_quadranti.png",
  plot = grafico_generale,
  width = 9.5,
  height = 7.5,
  dpi = 300
)