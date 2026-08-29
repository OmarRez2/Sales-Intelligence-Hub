# Sales Intelligence Hub

An end-to-end sales analytics portfolio project combining Python, SQL, Excel, and Power BI. The project cleans and validates transactional data, explores business performance, and presents the results through an interactive four-page dashboard.

![Sales Intelligence Hub](Screenshots/01-Landing.png)

> These screenshots were captured from the completed Power BI report. Open the `.pbix` file to explore the interactive filters and navigation.

## Business questions

- How are sales and profit changing over time?
- Which regions, states, categories, and products drive performance?
- Which customer segments contribute the most revenue?
- How efficiently are orders fulfilled across shipping modes?
- Where should management focus to improve growth and profitability?

## Key results

| KPI | Result |
|---|---:|
| Total sales | $1,116,515.01 |
| Net profit | $392,651.11 |
| Profit margin | 35.17% |
| Orders | 488 |
| Customers | 366 |
| Units sold | 3,831 |
| States covered | 40 |
| Average shipping duration | 4.01 days |

Additional findings:

- The West is the leading region with $341.2K in sales.
- Technology is the top category with $462.9K in sales.
- The Consumer segment contributes $591.6K in sales.
- California is the highest-performing state with $200.6K in sales.

## Dashboard pages

### Executive overview

![Executive Overview](Screenshots/02-Executive-Overview.png)

### Product and customer analysis

![Product and Customer Analysis](Screenshots/03-Product-Customer.png)

### Regional and operations analysis

![Regional and Operations Analysis](Screenshots/04-Regional-Operations.png)

## Tools and techniques

- **Power BI:** interactive dashboard, KPI cards, slicers, navigation, drill-through, DAX, and data modeling
- **Python:** data cleaning, validation, exploratory data analysis, and visualization with Pandas, NumPy, Matplotlib, and Seaborn
- **SQL Server:** analytical queries, aggregations, CTE-ready reporting workflow, and KPI views
- **Excel:** raw and cleaned datasets plus an exported analysis report

## Repository contents

| Path | Description |
|---|---|
| `Sales.ipynb` | Complete Python cleaning and exploratory analysis notebook |
| `Sales Analysis.sql` | KPI view queries for the final reporting model |
| `Sales_Intelligence_Dashboard.pbix` | Interactive Power BI dashboard |
| `Sales_Data.xlsx` | Raw source dataset |
| `Clean Sales data.xlsx` | Cleaned and validated dataset |
| `Sales_Analysis_Report.xlsx` | Excel analysis output |
| `Screenshots/` | Screenshots captured from the completed Power BI report |

## Run the notebook

1. Clone the repository.
2. Create and activate a Python environment.
3. Install the dependencies:

```bash
pip install -r requirements.txt
```

4. Start Jupyter and open `Sales.ipynb`:

```bash
jupyter notebook
```

The notebook expects `Sales_Data.xlsx` and `Clean Sales data.xlsx` in the repository root.

## SQL setup

The SQL scripts target Microsoft SQL Server and use a database named `SalesIntelligence`. Import the cleaned workbook into a table named `dbo.SalesData`, then run the queries in SQL Server Management Studio or the MSSQL extension for VS Code.

## Author

**Omar Rezk**

- [GitHub](https://github.com/OmarRez2)
- [LinkedIn](https://www.linkedin.com/in/omar-rezk-70868b211/)
- [Kaggle](https://www.kaggle.com/omarrezk)
