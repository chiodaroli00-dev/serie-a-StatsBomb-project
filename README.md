
# Tactical and Biostatistical Analysis — Serie A 2015/2016 (StatsBomb Open Data)

A data analysis project in **R** applied to professional football, developed using **Serie A 2015/2016** event data (380 matches) released by **StatsBomb Open Data**. The aim is to combine established match analysis metrics (`npxG` and spatial shot mapping) with **Survival Analysis** (*time-to-event*) methodologies from biostatistics to provide a rigorous assessment of team performance.

---

## 1. Attacking Quality and Defensive Solidity (`npxG`)

To evaluate the actual attacking threat created and conceded by each team, without the distortions associated with penalties, **Non-Penalty Expected Goals created (`npxG`)** and **conceded (`npxGA`)** were calculated across the entire league season.

![Serie A npxG Quadrants](serie_a_npxg_quadranti.png)

The chart provides a general comparison of the scoring opportunities created and conceded by each team, highlighting the balance between their attacking and defensive performance.

Juventus occupies the strongest position, creating around 55 npxG while conceding approximately 20. This reflects a solid defence combined with a proactive and high-quality attack, despite producing fewer absolute scoring opportunities than teams such as Roma or Napoli (which, however, also concede more defensively).

Teams such as Lazio, for example, are positioned around the middle of the chart. They create more chances than the Serie A average but are slightly below average in terms of limiting the quality of opportunities conceded. They would therefore need to strengthen their defensive structure to avoid wasting the opportunities they create in attack.

At the bottom of the chart is Frosinone, which, like most newly promoted teams, proves to be particularly weak in both attacking and defensive phases. With only 28 scoring opportunities created and well over 60 conceded, the team struggles to create chances in attack while allowing opponents considerable space defensively, also reflecting a significant technical gap.

### Key Findings

- **Four-quadrant analysis:** the dashed lines represent the league averages. Teams positioned in the **top-left quadrant** combine high attacking output (`npxG` above average) with a low quality of chances conceded (`npxGA` below average).
- **Net difference (`npxG - npxGA`):** the size and colour of the points immediately distinguish clubs with a positive differential (green) from those with a negative balance (red), providing a concise measure of tactical balance beyond individual match events.

*(Reference scripts: `03_serie_a_xg.R`, `05_shot_map_generale_serie_A.R`)*

---

## 2. Spatial Shot Analysis (Custom Shot Map)

To investigate the distribution of shots at individual club level, a **parametric R function** was implemented to reconstruct the attacking half of the pitch vertically, using accurate geometric proportions (goal at the top) and filtering out penalty kicks.

![Inter Shot Map](shot_map_inter_milan.png)

### Chart Interpretation

- **Geometry and visual hierarchy:** each point represents a shot. Its size is proportional to the `npxG` of the opportunity, while its colour distinguishes **goals** (red, displayed in the foreground) from **unsuccessful attempts** (grey).
- **Practical application:** the function allows standardized visual reports to be quickly generated for any team in the dataset, highlighting shot volume, central concentration within the penalty area, and average shot quality (`npxG/shots`).

### Key Findings

The Shot Map created for Inter during the 2015/2016 season shows that the team was able to create opportunities but struggled to convert them into goals. Indeed, out of 527 shots taken, only 47 resulted in goals (excluding penalties), with an average expected goals value per shot of 0.093.

The team is particularly effective inside the six-yard box, suggesting a strong ability to capitalize on set pieces (such as corners and free kicks) through headers and well-timed runs into the box.

However, Inter appears less effective with long-range attempts from outside the penalty area and shots taken just outside the penalty spot area. This may also be partly explained by the highly tactical nature of Italian football, where teams often adopt compact, deep defensive blocks that concentrate opposition players behind the ball. This makes it difficult for long-range shots to reach the goal without being blocked or deflected, encouraging teams to favour a style of play based on possession, crossing, and horizontal movements into attacking spaces.

*(Reference script: `04_shot_map_serie_a.R`)*

---

## 3. Survival Analysis: Time to First Goal (Home vs. Away)

By applying biostatistical tools (*Survival Analysis*) to the event **"first non-penalty goal scored in a match"**, each team-match observation was followed from minute `0` until the first goal was scored (`event = 1`) or censored at `90` minutes if no goal from open play or a set piece occurred (`event = 0`).

This resulted in a total of $n = 760$ observations: 380 home and 380 away.

![Survival Analysis: Time to First Goal](survival_km.png)

### Key Findings

- **Kaplan-Meier Curves and Log-Rank Test:** during the first 15 minutes, the two curves remain almost overlapping. However, from the 15th minute onwards, the curve for **home teams** drops noticeably below that of **away teams**. The **Log-Rank** test confirms a statistically significant difference ($\chi^2 = 11.2$, $\text{df} = 1$, $p = 0.00084$): home teams score **274** first non-penalty goals compared with 237 expected, while away teams score **229** compared with 266 expected.
- **Cox Regression Model:** estimating the *Hazard Ratio* (`HR`), with the *Home* condition as the reference category, playing **Away** significantly reduces the instantaneous rate of scoring the first goal ($\text{HR} = 0.742$, 95% CI: $0.623 - 0.885$, $p = 0.00089$). Inverting the ratio ($\exp(-\beta) = 1.347$), the home advantage increases a team's rate of scoring the opening goal by approximately **34.7%**.
- **Limitations and Future Developments:** the concordance of the univariate model ($\text{Concordance} = 0.533$) indicates that, although statistically significant, the home/away factor alone explains only a limited proportion of the individual variability across matches. The natural next step would be to incorporate continuous measures of attacking and defensive quality (`npxG` and `npxGA` per 90 minutes) as covariates in the Cox model.

*(Reference script: `06_survival_serie_a.R`)*

---

## 4. Repository Structure and Reproducibility

```text
statsbomb-project/
├── 01_setup.R                        # Package installation and loading
├── 02.competizioni.R                 # Exploration of StatsBomb competitions and seasons
├── 03_serie_a_xg.R                   # Serie A 2015/2016 event extraction and shot data cleaning (npxG)
├── 04_shot_map_serie_a.R             # Custom function for vertical Shot Maps
├── 05_shot_map_generale_serie_A.R    # Overall Serie A comparison: npxG created vs. conceded
├── 06_survival_serie_a.R             # Survival Analysis (Kaplan-Meier, Log-Rank, Cox)
├── output/                           # High-resolution charts (.png)
├── README.md                         # Summary report of findings
└── .gitignore                        # Exclusion of temporary files and local datasets (.rds)
```

---

## 5. Data Source and Reproducibility

Data source: **StatsBomb Open Data** ([GitHub repository](https://github.com/hudl/open-data/tree/master)).

The data used in this project comes from the public StatsBomb Open Data repository and refers to the 2015/2016 Italian Serie A season.

The analyses were developed in R using separate scripts to facilitate the readability, organization, and reproducibility of the workflow.

To reproduce the project:

1. Clone the GitHub repository.
2. Open the project in RStudio.
3. Run the scripts in numerical order.
4. Check that all R packages required by the scripts are installed and available.

---

## 6. About the Project

This project stems from my interest in applying statistics and programming to different fields.

My background in Biostatistics has allowed me to transfer statistical analysis, inference, and modelling methodologies to a Football Analytics problem.
