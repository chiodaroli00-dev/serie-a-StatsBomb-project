library(tidyverse)
library(survival)
library(survminer)
library(StatsBombR)

# 1. Estrazione dei match di Serie A

eventi_sa <- readRDS("data/eventi_serie_a_2015_16.rds")
comp_serie_a <- FreeCompetitions() %>%
  filter(competition_id == 12, season_id == 27)
partite_sa <- FreeMatches(comp_serie_a)


# 2. Controllo dei nomi

mappa_casa_trasferta <- partite_sa %>%
  select(
    match_id,
    Casa = home_team.home_team_name,
    Trasferta = away_team.away_team_name
  ) %>%
  pivot_longer(
    cols = c(Casa,Trasferta),
    names_to = "condizione",
    values_to = "team.name"
  ) %>%
  distinct(match_id, team.name, condizione)


# 3. Trovo il minuto del primo goal

primi_gol <- eventi_sa %>%
  filter(
    type.name == "Shot",
    shot.type.name != "Penalty",
    shot.outcome.name == "Goal"
  ) %>%
  mutate(tempo_minuto = minute + (second/60)) %>%
  group_by(match_id, team.name) %>%
  summarise(
    tempo_evento = min(tempo_minuto, na.rm = TRUE),
    evento_avvenuto = 1L,
    .groups = "drop"
  )


# 4. Costruzione dataset "sopravvivenza"

df_surv <- mappa_casa_trasferta %>%
  left_join(primi_gol, by = c("match_id","team.name")) %>%
  mutate(
    evento_avvenuto = if_else(is.na(evento_avvenuto), 0L, evento_avvenuto),
    tempo_analisi = if_else(evento_avvenuto == 1L, pmin(tempo_evento,90),90)
  )

cat("Osservazioni nel dataset di sopravvivenza: ", nrow(df_surv), "\n")
cat("Partite con almeno 1 goal non su rigore: ", sum(df_surv$evento_avvenuto), "\n")


# 5. Curva di Kaplan-Meier

fit_km <- survfit(Surv(time = tempo_analisi, event = evento_avvenuto) ~ condizione, data = df_surv)
logrank_test <- survdiff(Surv(time = tempo_analisi, event = evento_avvenuto) ~ condizione, data = df_surv)
print(logrank_test)

# Dai risultati emerge che le squadre in casa sbloccano il
# risultato con un tasso più elevato rispetto a quando giocano
# in trasferta indicando un possibile "effetto campo"


# 6. Grafico di KM

grafico_km <- ggsurvplot(
  fit_km,
  data = df_surv,
  conf.int = TRUE,
  pval = TRUE,
  pval.coord = c(5, 0.15),
  risk.table = TRUE,
  xlab = " Match Time (minutes)",
  ylab = "Proability of Not Yet Having Scored",
  title = "Time to First Non-Penalty Goal By Team",
  subtitle = "Teams without an event are censored at 90 minutes | Penalty goals excluded",
  legend.title = "Team Location",
  legend.labs = c("Home Team","Away Team"),
  palette = c("#0077b6", "#e76f51"),
  ggtheme = theme_minimal(base_size = 12)
)

print(grafico_km)

# La curva di Kaplan-Meier conferma un vantaggio strutturale del fattore campo sul tempo
# al primo gol (non su rigore): le due condizioni viaggiano su ritmi simili nel primo quarto
# d'ora, ma da quel momento in poi le squadre che giocano in casa sbloccano il risultato con
# maggior conitnuità, chiudendo con una quota inferiore di gare senza gol su azione o calcio 
# piazzato rispetto alle trasferte

dir.create("output", showWarnings = FALSE)
png("output/survival_km.png", width = 2700, height = 2250, res = 300)
print(grafico_km)
dev.off()


# 7. Modello di Cox

mod_cox <- coxph(Surv(time = tempo_analisi, event = evento_avvenuto) ~ condizione, data = df_surv)
summary(mod_cox)

# Nel modello di Cox sul tempo al primo gol (503 eventi su 760 partite), giocare in trasferta
# è associato ad un tasso significativamente inferiore di trovare la prima rete rispetto a 
# quando si gioca in casa (HR = 0.742, IC 95%: [0.623,0.885]), equivalente ad un tasso circa
# 1.35 volte superiore per le squadre di casa. La concordanza ottenuta, pari a 0.533, indica 
# che la sola condizione casa/trasferta spiega solo una parte della variabilità, rendendo 
# naturale integrare covariate tattiche e di qualità delle occasioni (npxG)