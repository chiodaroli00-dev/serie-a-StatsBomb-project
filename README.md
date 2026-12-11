# Analisi Tattica e Biostatistica — Serie A 2015/2016 (StatsBomb Open Data)

Progetto di data analysis in **R** applicato al calcio professionistico, sviluppato sugli eventi della **Serie A 2015/2016** (380 partite) rilasciati da **StatsBomb Open Data**. L'obiettivo è integrare metriche consolidate di match analysis (`npxG` e mappatura spaziale dei tiri) con metodologie biostatistiche di **Survival Analysis** (*time-to-event*) per offrire una lettura rigorosa delle prestazioni di squadra.

---

## 1. Qualità offensiva e solidità difensiva (`npxG`)

Per valutare la reale pericolosità prodotta e concessa dalle squadre senza le distorsioni legate ai calci di rigore, sono stati calcolati i **Non-Penalty Expected Goals creati (`npxG`)** e **subiti (`npxGA`)** lungo l'intero campionato.

![Serie A npxG Quadranti](output/serie_a_npxg_quadranti.png)

Il grafico aiuta a confrontare, generalmente, le occasioni da goal create e quelle concesse mettendo in evidenza il bilanciamento offensivo e difensivo delle varie squadre.

La posizione migliore è occupata dalla Juventus che crea attorno ai 55 npxG e concede attorno ai 20, sintomo di una difesa solida e di un attacco propositivo e di qualità nonostante, a livello assoluto di numeri, crei meno occasioni da goal rispetto a squadre come Roma o Napoli (che però concedono di più in fase difensiva).

Squadre come la Lazio, ad esempio, si collocano a metà del grafico. Crea più della media della Serie A ma è leggermente al di sotto della media di occasioni concesse, dovrà dunque rinforzarsi dietro per non sprecare le occasioni che crea in attacco.

Fanalino di coda è il Frosinone che, come la maggior parte delle squadre neo-promosse, risulta essere molto debole sia in fase offensiva che difensiva. Con solo 28 occasioni da gol create e ben più di 60 concesse mostra come la squadra faccia fatica a creare in attacco e concede molto spazio agli avversari deitro, sintomo anche di un divario tecnico elevato.


### Principali evidenze
* **Lettura a quattro quadranti:** le linee tratteggiate rappresentano le medie del campionato. Le squadre posizionate nel quadrante **in alto a sinistra** combinano un'elevata produzione offensiva (`npxG` sopra la media) con una bassa qualità delle occasioni concesse (`npxGA` sotto la media).
* **Saldo netto (`npxG - npxGA`):** la dimensione e il colore dei punti distinguono immediatamente i club con differenziale positivo (verde) da quelli con saldo negativo (rosso), fornendo una misura sintetica dell'equilibrio tattico al di là dei singoli episodi.

*(Script di riferimento: `03_serie_a_xg.R`, `05_shot_map_generale_serie_A.R`)*

---

## 2. Analisi spaziale dei tiri (Shot Map personalizzata)

Per approfondire la distribuzione delle conclusioni a livello di singolo club, è stata implementata una **funzione parametrica in R** che ricostruisce in verticale la metà campo d'attacco con proporzioni geometriche reali (porta in alto), filtrando i tiri non da rigore.

![Shot Map Inter](output/shot_map_inter_milan.png)

### Lettura del grafico
* **Geometria e gerarchia visiva:** ogni punto rappresenta un tiro; la dimensione è proporzionale all'`npxG` dell'occasione, mentre il colore distingue i **gol** (in rosso, sovrapposti in primo piano) dalle conclusioni **non trasformate** (in grigio).
* **Applicabilità operativa:** la funzione consente di generare rapidamente report visivi standardizzati per qualsiasi squadra del dataset, evidenziando volume di tiro, concentrazione centrale in area di rigore e qualità media per conclusione (`npxG/tiro`).

### Evidenze risultanti

Dalla Shot Map creata per la squadra Inter, nella stagione 2015/2016, si nota come la squadra crei ma fatichi a realizzare. Difatti su 527 tiri effettuati solo 47 sono andati a segno (esclusi i rigori) con una media di gol attesi per tiro pari a 0.093.

La squadra è molto forte all'interno dell'area piccola, sintomo di una ottima capacità di colpire su calci piazzati (come angoli o punizioni) con colpi di testa o inserimenti. Rimane tuttavia debole nelle conclusioni dalla distanza, quelle fuori dall'area, e in quelle di poco fuori gli 11 metri. Questo però potrebbe essere dovuto anche all'estrema tatticità del campionato italiano orgaizzato spesso con blocchi bassi e stretti in larghezza che concentrano i giocatori avversari dietro la linea del pallone rendendo difficile alle conclusioni dalla distanza arrivare in porta senza essere deviate o respinte, portando così le squadre a preferire un sistema di gioco basato su possesso palla, cross e inserimenti orizzontali.

*(Script di riferimento: `04_shot_map_serie_a.R`)*

---

## 3. Survival Analysis: tempo al primo gol (Casa vs. Trasferta)

Applicando gli strumenti della biostatistica (*analisi di sopravvivenza*) all'evento **"primo gol non su rigore realizzato nel match"**, ciascuna squadra-partita è stata seguita dal minuto `0` fino al momento della prima rete (`evento = 1`) oppure censurata a `90` minuti in assenza di gol su azione o palla inattiva (`evento = 0`, per un totale di $n = 760$ osservazioni: 380 in casa e 380 in trasferta).

![Sopravvivenza al primo gol](output/survival_km.png)


### Principali evidenze
* **Curve di Kaplan-Meier e Test Log-Rank:** nel primo quarto d'ora le due curve procedono quasi sovrapposte, ma a partire dal secondo quarto d'ora la curva delle squadre in **Casa** scende sensibilmente più in basso rispetto a quella delle squadre in **Trasferta**. Il test **Log-Rank** conferma una differenza statisticamente significativa ($\chi^2 = 11.2$, $\text{gdl} = 1$, $p = 0.00084$): in casa si osservano **274** primi gol non da rigore contro **237** attesi, mentre in trasferta se ne osservano **229** contro **266** attesi.
* **Modello di regressione di Cox:** stimando l'*Hazard Ratio* (`HR`) con la condizione *Casa* come riferimento, giocare in **Trasferta** riduce significativamente il tasso istantaneo di segnare il primo gol ($\text{HR} = 0.742$, IC 95%: $0.623 - 0.885$, $p = 0.00089$). Ribaltando il rapporto ($\exp(-\beta) = 1.347$), il fattore campo aumenta di circa il **34,7%** il tasso con cui una squadra riesce a sbloccare il risultato.
* **Limiti e sviluppi futuri:** la concordanza del modello univariato ($\text{Concordance} = 0.533$) indica che, pur essendo significativo, il solo fattore casa/trasferta spiega una quota limitata della variabilità individuale dei match; il passo successivo naturale consiste nell'integrare nel modello di Cox covariate continue di qualità offensiva e difensiva (`npxG` e `npxGA` per 90 minuti).

*(Script di riferimento: `06_survival_serie_a.R`)*

---

## 4. Struttura della repository e riproducibilità

```text
statsbomb-project/
├── 01_setup.R                        # Installazione e caricamento pacchetti
├── 02.competizioni.R                 # Esplorazione competizioni e stagioni StatsBomb
├── 03_serie_a_xg.R                   # Estrazione eventi Serie A 2015/2016 e pulizia tiri (npxG)
├── 04_shot_map_serie_a.R             # Funzione personalizzata per Shot Map verticali
├── 05_shot_map_generale_serie_A.R    # Confronto generale Serie A: npxG creati vs. subiti
├── 06_survival_serie_a.R             # Analisi di sopravvivenza (Kaplan-Meier, Log-Rank, Cox)
├── output/                           # Grafici ad alta risoluzione (.png)
├── README.md                         # Report sintetico dei risultati
└── .gitignore                        # Esclusione file temporanei e dataset locali (.rds)
