# Indian Electoral Landscape 2024
### A Data-Driven Analysis of India's General Election Results

## Overview

The **Indian Electoral Landscape 2024** project analyses the results of India's 2024 General Election to understand the distribution of parliamentary representation across political parties, states and constituencies.

Using SQL for data analysis and Tableau for visualisation, the project examines state-wise electoral performance, vote-to-seat conversion, regional party representation and constituency-level electoral competitiveness.

The objective is to identify meaningful patterns in election results and understand how votes translate into parliamentary representation in India's multiparty political system.

## Research Questions

This project focuses on four key questions:

1. How does the electoral performance of the Bharatiya Janata Party (BJP) compare with the Indian National Congress (INC) across states?
2. How do political parties differ in converting vote share into seat share?
3. What role do regional parties play in the distribution of parliamentary representation?
4. Which constituencies experienced the closest electoral contests?

## Tools & Technologies

- **MySQL** – Data querying, aggregation and analysis.
- **Tableau Public** – Data visualisation and presentation.
- **Microsoft Excel** – Data inspection and preparation.

## Key Areas of Analysis

### 1. State-wise Electoral Performance
Comparison of BJP and INC seats won across Indian states to examine their relative electoral strength.

### 2. Vote-to-Seat Conversion
Analysis of the relationship between a party's vote share and its share of parliamentary seats.

**Conversion Ratio:**

`Seat Share (%) / Vote Share (%)`

A ratio above 1 indicates that a party's seat share is higher than its vote share, while a ratio below 1 indicates the opposite.

### 3. Regional Party Representation
Examination of the representation of political parties beyond the two national parties, highlighting the multiparty nature of India's electoral landscape.

### 4. Constituency-level Competitiveness
Analysis of winning margins to identify closely contested constituencies and understand variations in electoral competition.

## Methodology

1. Imported and inspected the General Election 2024 results dataset.
2. Used SQL queries to aggregate party-wise, state-wise and constituency-level results.
3. Calculated vote share, seat share and vote-to-seat conversion ratios.
4. Analysed winning margins to identify competitive constituencies.
5. Developed visualisations to communicate the findings.

## Key Observations

- Electoral strength varies considerably across states.
- Vote share and seat share are not always proportional.
- Regional parties form an important part of India's parliamentary representation.
- Constituency-level winning margins reveal differences in electoral competitiveness.

*These observations are descriptive patterns from the 2024 results dataset, not proof of campaign effectiveness or voter behaviour.*

## Project Structure

```text
Indian-Electoral-Landscape-2024/
│
├── SQL/
│   ├── Statewise_Analysis.sql
│   ├── Vote_Seat_Conversion.sql
│   └── Constituency_Analysis.sql
│
├── Visualizations/
│   └── Tableau_Charts/
│
├── Report/
│   └── Research_Report.pdf
│
├── Data/
│   └── Dataset_Source.md
│
└── README.md
```

## Dataset

The project uses General Election 2024 candidate-level results data, containing fields such as:

- State
- Constituency
- Candidate
- Political Party
- EVM Votes
- Postal Votes
- Total Votes
- Percentage of Votes
- Election Result

The original dataset is not included in this repository. Refer to `Data/Dataset_Source.md` for dataset source information.

## Limitations

- The analysis is restricted to the 2024 General Election results.
- The findings describe electoral outcomes and do not establish causal relationships.
- Winning margins cannot independently establish whether a constituency was considered competitive before the election.
- The analysis does not include campaign expenditure, voter demographics or historical election comparisons.

## Deliverables

- SQL queries used for data analysis.
- Tableau visualisations.
- A research report summarising findings and observations.

## Author

**Siddharth Bhagwat**

Data Analytics | SQL | Business Intelligence | Political Research

---

*This project is an independent data analytics study of India's General Election 2024.*