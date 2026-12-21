# Football Analytics & Biostatistical Modelling — Serie A 2015/2016 (StatsBomb Open Data)

A data analysis project in **R** exploring the application of statistical methods to professional football, using event data from the **2015/2016 Italian Serie A season** (380 matches), provided by **StatsBomb Open Data**. The project combines established football performance metrics (`npxG` and spatial shot mapping) with **Survival Analysis** (*time-to-event*) methodologies from biostatistics to provide a rigorous assessment of team performance.

---

## 1. Attacking Output and Defensive Performance (`npxG`)

To evaluate the attacking output and defensive performance of each team, **Non-Penalty Expected Goals** were calculated across the entire league season.

The analysis considers:

- `npxG`: Non-Penalty Expected Goals for — the quality of scoring opportunities created.
- `npxGA`: Non-Penalty Expected Goals against — the quality of scoring opportunities conceded.

By excluding penalties, these metrics provide a more consistent comparison of teams' attacking and defensive performances, reducing the influence of penalty situations.

![Serie A npxG Quadrants](serie_a_npxg_quadranti.png)

The scatter plot compares the attacking output and defensive performance of all Serie A teams, highlighting their relative strengths and weaknesses.

Juventus occupies the strongest position in the analysis, creating approximately 55 npxG while conceding around 20 npxGA. This reflects an excellent balance between attacking production and defensive solidity, despite generating fewer absolute scoring opportunities than teams such as Roma and Napoli, which also concede more.

Lazio is positioned around the middle of the chart, creating more chances than the league average but also conceding slightly more than the average team. This suggests room for improvement in defensive performance.

At the opposite end, Frosinone displays considerable difficulties in both phases of play. With approximately 28 npxG created and well over 60 npxGA conceded, the team struggles to generate quality scoring opportunities while allowing opponents to create numerous dangerous situations.

### Key Findings

- **Four-quadrant analysis:** dashed lines represent league averages. Teams in the **top-left quadrant** combine above-average attacking output (`npxG`) with below-average npxG conceded (`npxGA`).
- **Net difference (`npxG - npxGA`):** point size and colour distinguish teams with a positive differential (green) from those with a negative balance (red), providing a concise measure of overall attacking and defensive balance.

*(Reference scripts: `03_serie_a_xg.R`, `05_shot_map_generale_serie_A.R`)*

---

## 2. Spatial Shot Analysis (Custom Shot Map)

To investigate shot distribution at individual team level, a **parametric R function** was developed to reconstruct the attacking half of a football pitch in a vertical layout, preserving accurate geometric proportions and placing the goal at the top.

Penalty kicks were excluded to ensure consistency with the non-penalty expected goals analysis.

![Inter Shot Map](shot_map_inter_milan.png)

### Chart Interpretation

- **Shot location and quality:** each point represents an individual shot. Point size is proportional to the opportunity's `npxG`, providing a visual representation of shot quality.
- **Goal identification:** point colour distinguishes successful attempts (red, displayed in the foreground) from unsuccessful attempts (grey).
- **Practical application:** the custom function allows standardized shot maps to be generated for any team in the dataset, highlighting shot volume, spatial concentration and average shot quality (`npxG / shots`).

### Key Findings

The shot map for Inter during the 2015/2016 season shows that the team generated a considerable number of shooting opportunities but struggled to convert them into goals.

Out of 527 non-penalty shots, only 47 resulted in goals, with an average expected goals value per shot of approximately 0.093.

The concentration of shots inside the six-yard box highlights Inter's ability to generate high-quality opportunities from close range. Some of these situations may be associated with set pieces, although further analysis would be needed to establish this relationship.

Conversely, the distribution also shows a considerable number of attempts from outside the penalty area and from less favourable central positions. These shots generally have lower expected goals values, reflecting the difficulty of generating high-quality opportunities against compact defensive structures.

This pattern is consistent with the tactical characteristics of Italian football, where organized defensive blocks can limit access to dangerous central areas and force attacking teams to rely on wider movements, crosses and attempts from distance.

*(Reference script: `04_shot_map_serie_a.R`)*

---

## 3. Survival Analysis: Time to First Goal (Home vs. Away)

Survival Analysis was applied to investigate whether playing at home influences the time required to score the first non-penalty goal in a match.

The event of interest was defined as the **first non-penalty goal scored by each team during a match**.

Each team-match observation was followed from minute `0` until the first non-penalty goal was scored (`event = 1`) or censored at `90` minutes if no such goal occurred (`event = 0`).

This resulted in a total of **760 team-match observations**: 380 home and 380 away.

![Survival Analysis: Time to First Goal](survival_km.png)

### Key Findings

- **Kaplan-Meier Curves and Log-Rank Test:** during the first 15 minutes, the two survival curves remain almost overlapping. From approximately the 15th minute onwards, the curve for home teams drops more noticeably than that for away teams, suggesting a higher rate of scoring the first non-penalty goal. The Log-Rank test identifies a statistically significant difference between the two groups ($\chi^2 = 11.2$, $\text{df} = 1$, $p = 0.00084$).

  Home teams scored 274 first non-penalty goals, compared with 237 expected under the null hypothesis, while away teams scored 229 compared with 266 expected.

- **Cox Proportional Hazards Regression:** a Cox regression model was fitted using the home condition as the reference category. Playing away was associated with a significantly lower instantaneous rate of scoring the first non-penalty goal ($\text{HR} = 0.742$, 95% CI: $0.623 - 0.885$, $p = 0.00089$).

  Inverting the hazard ratio ($1 / 0.742 = 1.347$), the estimated instantaneous rate of scoring the first goal was approximately 34.7% higher for home teams compared with away teams.

- **Model Performance and Limitations:** the model's concordance index ($C = 0.533$) indicates limited discriminatory ability. Although the home/away effect is statistically significant, this single predictor captures only a small proportion of the variability in the time to the first goal.

  Another methodological consideration is that observations from the same match are potentially dependent, since each match contributes one home-team observation and one away-team observation. This dependence should be considered when developing more advanced models.

### Future Developments

A natural extension would be to incorporate continuous measures of attacking and defensive quality, such as `npxG` and `npxGA` per 90 minutes, as covariates in the Cox regression model.

Further improvements could include accounting for within-match dependence and investigating whether the proportional hazards assumption holds across the observation period.

*(Reference script: `06_survival_serie_a.R`)*

---

## 4. Repository Structure and Reproducibility

```text
statsbomb-project/
├── 01_setup.R                        # Package installation and loading
├── 02.competizioni.R                 # Exploration of StatsBomb competitions and seasons
├── 03_serie_a_xg.R                   # Serie A event extraction and npxG calculation
├── 04_shot_map_serie_a.R             # Custom function for vertical shot maps
├── 05_shot_map_generale_serie_A.R    # League-wide npxG comparison
├── 06_survival_serie_a.R             # Survival Analysis (Kaplan-Meier, Log-Rank, Cox)
├── output/                           # High-resolution charts (.png)
├── README.md                         # Project documentation and findings
└── .gitignore                        # Exclusion of temporary files and local datasets
```

---

## 5. Data Source and Reproducibility

Data source: **StatsBomb Open Data** ([GitHub repository](https://github.com/hudl/open-data/tree/master)).

The data used in this project comes from the public StatsBomb Open Data repository and refers to the 2015/2016 Italian Serie A season.

The analyses were developed in R using separate scripts to facilitate the readability, organization, and reproducibility of the workflow.

To **reproduce** the project:

1. Clone the GitHub repository.
2. Open the project in RStudio.
3. Run the scripts in numerical order.
4. Check that all R packages required by the scripts are installed and available.

---

## 6. About the Project

This project reflects my interest in applying statistical methods and programming to real-world problems beyond traditional biomedical research.

Drawing on my background in Biostatistics, I explored how statistical inference, survival analysis and data visualization can be adapted to football analytics.

The project demonstrates the versatility of quantitative methods across different domains, combining statistical rigour with practical applications in sports performance analysis.
