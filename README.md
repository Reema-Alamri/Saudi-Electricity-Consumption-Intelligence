<div align="center">

# Saudi Electricity Consumption Intelligence

### An End-to-End Data Analytics & Business Intelligence Project

**Turning official Saudi electricity statistics into clear, verifiable analytical insights.**

[Dashboard Preview](documentation/Dashboard_Preview.pdf) · [Power BI Report](powerbi/Saudi_Electricity_Analysis.pbix) · [Jupyter Notebook](notebooks/Saudi_Electricity_Analysis.ipynb) · [SQL Analysis](sql/electricity_analysis.sql)

</div>

---

## Dashboard Preview

<p align="center">
  <img src="documentation/01_Executive_Overview.png" alt="Executive Overview dashboard showing national electricity consumption KPIs and the 2021–2024 trend" width="100%">
</p>

<p align="center">
  <em>Executive Overview — national consumption, regional sales, annual growth, and coverage indicators.</em>
</p>

**Explore all four dashboard pages:** [Open the PDF preview](documentation/Dashboard_Preview.pdf).

---

## Project Overview

Saudi Electricity Consumption Intelligence is an end-to-end analytics project that examines how electricity is consumed across Saudi Arabia.

It uses the *Electrical Energy Statistics 2024* workbook published by the **General Authority for Statistics (GASTAT)** (the workbook cites the Ministry of Energy as the underlying source) to analyze:

- **National consumption by sector, 2021–2024** — five consumption sectors across four years.
- **Regional electricity sales, 2024** — five sectors across the Kingdom's 13 administrative regions.

The workflow combines Python-based data preparation and validation, a SQLite database, analytical SQL, a Power BI data model with DAX measures, and a four-page interactive report. The goal is to turn published statistics into findings that can support demand analysis and electricity infrastructure planning.

## Business Questions

- How has national electricity consumption changed between 2021 and 2024?
- Which sectors contribute the largest shares of national consumption?
- Which sectors grew the most, in percentage terms and in absolute terms?
- What drove the 2024 increase in national consumption?
- How are electricity sales distributed across the 13 regions?
- Where is industrial electricity demand most concentrated?
- Do the regional and national datasets reconcile?

## Key Findings

| Finding | Result | What it indicates |
|---|---:|---|
| Regional concentration | **72.9%** | Riyadh (25.7%), the Eastern Province (24.5%) and Makkah (22.7%) together account for 72.9% of 2024 regional sales; the other ten regions share 27.1%. |
| Industrial concentration | **43.88%** | Industry makes up 43.88% of Eastern Province sales, the highest share in the country; Al-Madinah is second at 29.47%, and every other region is at or below 10.2%. |
| Residential demand | **47.35%** | Residential is the largest sector at 161,207 GWh (2024) and contributed **62.74%** of the 2024 increase in national consumption. |
| Commercial growth | **+29.23%** | Commercial recorded the highest growth between 2021 and 2024, but fell 0.53% in 2024 after growing 17.74% in 2023. |
| Growth in volume vs. percentage | **+18,723 GWh** | Residential added more energy (+18,723 GWh) than commercial (+13,304 GWh), even though commercial grew faster in percentage terms. |
| National annual growth | **+4.11%** | National consumption rose from 327,001 GWh (2023) to 340,430 GWh (2024). Government was the only sector to decline over 2021–2024 (−1.54%). |

> Regional sales and national consumption are reported under different statistical definitions and are analyzed as separate datasets, not interchangeable measures (see [Methodological Notes](#methodological-notes)).

## Dashboard

The Power BI report contains four pages (1920 × 1080):

| Page | Focus |
|---|---|
| **01 — Executive Overview** | Headline KPIs (national consumption, regional sales, 2024 growth, regions and sectors covered) and the 2021–2024 national trend. |
| **02 — Regional Analysis** | Sales by region, sector composition per region, and industrial share by region, with region and sector slicers. |
| **03 — Sector Analysis** | Sector trends over time, 2024 sector shares, consumption levels, and 2021–2024 growth. |
| **04 — Key Findings & Insights** | The main findings and what they may imply for demand and infrastructure planning. |

### Dashboard screenshots

<p align="center">
  <img src="documentation/02_Regional_Analysis.png" alt="Regional Analysis dashboard" width="100%">
  <br><em>Regional Analysis</em>
</p>

<p align="center">
  <img src="documentation/03_Sector_Analysis.png" alt="Sector Analysis dashboard" width="100%">
  <br><em>Sector Analysis</em>
</p>

<p align="center">
  <img src="documentation/04_Key_Findings.png" alt="Key Findings and Insights dashboard" width="100%">
  <br><em>Key Findings &amp; Insights</em>
</p>

## Tools & Technologies

| Technology | Application |
|---|---|
| **Python** | Data extraction, cleaning, validation, and analysis |
| **Pandas / NumPy** | Reshaping, aggregation, and growth calculations |
| **Matplotlib** | Exploratory charts |
| **Jupyter Notebook** | Reproducible analytical workflow |
| **SQLite** | Relational storage of the analytical tables |
| **SQL** | CTEs and window functions (`RANK`, `ROW_NUMBER`, `LAG`, `SUM() OVER`) |
| **Microsoft Power BI** | Data modeling (fact and dimension tables) and interactive reporting |
| **DAX** | Measures for totals, growth, shares, and coverage KPIs |

## Analytical Workflow

1. **Source review:** Inspected the 15-sheet GASTAT workbook and selected the relevant tables (sheets 6, 7, and 8).
2. **Data preparation:** Cleaned and reshaped the selected tables with Pandas into long format (one row per year/region and sector).
3. **Validation:** Checked row counts, missing values, and duplicates, and confirmed that the sector sums reconcile with the official national totals.
4. **Database development:** Loaded two tables into SQLite: `electricity_sales` (65 rows) and `sector_consumption` (20 rows).
5. **SQL analysis:** Wrote eight analytical queries covering regional ranking, concentration, industrial share, dominant sectors, year-over-year growth, growth contribution, and reconciliation.
6. **Power BI modeling:** Built the model from the two fact tables and the `DimRegion`, `DimSector`, and `DimYear` dimension tables, with DAX measures.
7. **Reporting:** Designed a four-page dashboard that communicates the findings and their planning implications.

## Data Sources & Scope

**Publisher:** General Authority for Statistics (GASTAT)  
**Underlying source cited in the workbook:** Ministry of Energy  
**Source workbook:** `Electrical Energy Statistics 2024 EN.xlsx`

| Dataset | Source sheet | Coverage | Rows |
|---|---|---|---:|
| Regional Electricity Sales | 7 | 13 regions × 5 sectors, 2024 | 65 |
| National Electricity Consumption | 8 | 5 sectors × 4 years, 2021–2024 | 20 |
| Official annual totals (validation only) | 6 | National totals, used to check sheet 8 | — |

The original workbook is stored in `data/raw/`; the cleaned datasets are stored in `data/processed/`.

### SQL Analysis

All queries live in [`sql/electricity_analysis.sql`](sql/electricity_analysis.sql) and are executed from the notebook, so the notebook and the SQL file always match.

| # | Question |
|---:|---|
| 1 | Regional sales, share of the total, and rank |
| 2 | Cumulative share of the top three regions |
| 3 | Industrial share of sales by region |
| 4 | Dominant sector in each of the five largest regions |
| 5 | Year-over-year growth by sector (`LAG`) |
| 6 | 2021–2024 growth by sector, ranked by percentage and by absolute change |
| 7 | Each sector's contribution to the 2024 national increase |
| 8 | Reconciliation of regional sales and national consumption |

## Methodological Notes

- **Two definitions, two datasets.** Regional *electricity sales* and national *electricity consumption* are published under different definitions, so they are analyzed separately and never merged into one measure.
- **Reconciliation (2024).** Regional sales total **340,376 GWh**; national consumption totals **340,430 GWh**. The difference is **54 GWh (0.016%)**. It is documented, not adjusted.
- **Official totals are rounded.** The source publishes national totals with a "≈" sign, so sector sums can differ from them by a few GWh. The notebook validates the match within a 0.01% tolerance.
- **Coverage of the grid.** Per the workbook's footnote, the national sector data covers only the system connected to the carrier.
- **"Other" sector.** In the source, this category includes agricultural, health, educational, and water desalination consumption.
- **Published values are used as-is.** For example, Tabuk's commercial sales appear in the source as 43 GWh, far below comparable regions; the value is kept exactly as published.
- **Naming.** The Eastern Province appears as *Eastern region* in the source data and processed files.

### Scope limitations

- Regional analysis covers **2024 only**, so no regional year-over-year comparison is made.
- National sector analysis covers **2021–2024**.
- The analysis is descriptive: it does not normalize by population, climate, or economic activity, and it does not forecast.

## Repository Guide

```text
Saudi_Electricity_Consumption_Intelligence/
├── data/
│   ├── raw/          Electrical Energy Statistics 2024 EN.xlsx
│   └── processed/    regional_electricity_sales.csv · sector_consumption.csv
├── database/         saudi_electricity.db
├── notebooks/        Saudi_Electricity_Analysis.ipynb
├── sql/              electricity_analysis.sql
├── powerbi/          Saudi_Electricity_Analysis.pbix
├── documentation/    dashboard screenshots + Dashboard_Preview.pdf
├── requirements.txt
└── README.md
```

| Folder / File | Description |
|---|---|
| `data/raw/` | Original GASTAT Excel workbook |
| `data/processed/` | Cleaned long-format CSV datasets used by SQLite and Power BI |
| `database/saudi_electricity.db` | SQLite database with `electricity_sales` and `sector_consumption` |
| `notebooks/Saudi_Electricity_Analysis.ipynb` | Preparation, validation, exploratory charts, SQL execution, and export |
| `sql/electricity_analysis.sql` | The eight analytical SQL queries |
| `powerbi/Saudi_Electricity_Analysis.pbix` | Power BI report (four pages) |
| `documentation/` | Dashboard screenshots and the PDF preview |

## How to Reproduce

1. Clone or download the repository.
2. Install the dependencies:
   ```bash
   pip install -r requirements.txt
   ```
3. Open `notebooks/Saudi_Electricity_Analysis.ipynb` from the `notebooks/` folder and choose **Kernel → Restart & Run All**. The notebook locates the project folder automatically and rebuilds the processed CSV files and the SQLite database.
4. To explore the report, open `powerbi/Saudi_Electricity_Analysis.pbix` in **Power BI Desktop**. The `.pbix` file is not rendered interactively on GitHub; use the screenshots or the PDF preview for a quick look.

## Quick Access

- [Dashboard preview (PDF)](documentation/Dashboard_Preview.pdf)
- [Power BI report file](powerbi/Saudi_Electricity_Analysis.pbix)
- [Python notebook](notebooks/Saudi_Electricity_Analysis.ipynb)
- [SQL queries](sql/electricity_analysis.sql)
- [Original GASTAT workbook](data/raw/Electrical%20Energy%20Statistics%202024%20EN.xlsx)
- [SQLite database](database/saudi_electricity.db)

## Project Objective

This project demonstrates a complete analytical workflow: sourcing official statistics, validating and structuring them, querying them with analytical SQL, modeling them in Power BI, and communicating the results clearly.

It showcases practical skills in data cleaning and validation, exploratory analysis, relational data handling, window-function SQL, Power BI data modeling, DAX, and insight communication.
