library(tidyverse)
library(StatsBombR)

# 1. Filtro la Serie A dall'elenco delle competizioni

comp_serie_a <- FreeCompetitions() %>% filter(competition_id==12, season_id==27)

# 2. Scarico le 380 partite

partite_sa <- FreeMatches(comp_serie_a)
cat("Partite Serie A scaricate:",nrow(partite_sa),"\n")

# 3. Scarico tutti gli eventi della stagione

eventi_sa <- free_allevents(MatchesDF = partite_sa)

# 4. Pulisco le coordinate

eventi_sa <- allclean(eventi_sa)

# 5. Salvo su disco

dir.create("data",showWarnings = FALSE)
saveRDS(eventi_sa, "data/eventi_serie_a_2015_16.rds")
cat("Totale righe:", nrow(eventi_sa),"\n")


# 6. Filtro solo i tiri ("Shot") ed escludo i rigori ("Penalty")

tiri_sa <- eventi_sa %>%
  filter(type.name == "Shot", shot.type.name != "Penalty") %>%
  select(
    match_id,
    minute,
    second,
    team.name,
    player.name,
    location.x,
    location.y,
    shot.statsbomb_xg,
    shot.outcome.name,
    shot.body_part.name,
    shot.type.name,
    shot.technique.name
  ) %>%
  mutate(
    is_goal = if_else(shot.outcome.name == "Goal", 1, 0)
  )

cat("Tiri non su rigore estratti:", nrow(tiri_sa), "\n")
View(head(tiri_sa, 100))
saveRDS(tiri_sa, "data/tiri_serie_a_clean.rds")


# 7. Prima analisi: Over/Under Performance

# SI osserva chi ha creato più qualità di tiro (npxG), chi ha segnato di più
# e chi ha finalizzato meglio

classifica_xg_squadre <- tiri_sa %>%
  group_by(team.name) %>%
  summarise(
    tiri = n(),
    gol = sum(is_goal),
    npxG = round(sum(shot.statsbomb_xg, na.rm = TRUE), 2),
    differenza = round(gol - npxG, 2),
    xg_per_tiro = round(mean(shot.statsbomb_xg, na.rm = TRUE), 3)
  ) %>%
  arrange(desc(npxG))

View(classifica_xg_squadre)