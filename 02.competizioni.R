library(tidyverse)
library(StatsBombR)

# Scarico elenco competizioni e si osservano le prime righe

competizioni <- FreeCompetitions()
View(competizioni)
