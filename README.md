# Sales Intelligence Hub

<p>
  <picture>
    <source media="(max-width: 1011px)" srcset="assets/finding-phone.svg">
    <img src="assets/finding.svg" width="100%" alt="Sales Hub: the South, the smallest region, keeps the best margin, 38.5%. West $341K at 34.5%, Central $308K at 33.8%, East $286K at 35.3%, South $181K at 38.5%.">
  </picture>
</p>

Across all regions the margin is 35.17%. The West sells the most, at 34.5%.

[Case study](https://omarrez2.github.io/projects/sales-intelligence-hub/) · [Power BI report](Sales_Intelligence_Dashboard.pbix) · [SQL queries](Sales%20Analysis.sql) · [Notebook](Sales.ipynb)

![Executive Overview page showing total sales, net profit, margin and shipping days, a quarterly sales and profit trend, and sales by region, category and client segment](Screenshots/02-Executive-Overview.png)

## The question

Where does profitable growth come from, and which regions, categories and customers deserve attention next? The data is a public dataset of orders from January 2014 to December 2017.

## What I found

| KPI | Result |
|---|---:|
| Total sales | $1,116,515.01 |
| Net profit | $392,651.11 |
| Orders | 488 |
| Customers | 366 |
| States covered | 40 |
| Average shipping time per order | 4.01 days |

- Ranking regions by sales and by margin gives different answers. The West sells the most ($341.2K) at a 34.5% margin.
- Technology leads the categories on both sales ($462.9K) and margin (36.9%).
- California alone brings in $200.6K, more than the whole South.
- Sales were lower in 2017 ($251.2K) than in 2014 ($323.2K), although orders rose from 100 to 151. Margin improved every year.

My advice from these results, not tested in any business: show margin beside sales in every regional view, find out what keeps margin high in the South before setting targets there, and watch the dependence on California.

## What I built

- A Python notebook that cleans and explores the raw orders with Pandas, NumPy, Matplotlib and Seaborn.
- SQL Server queries and KPI views.
- A six-sheet Excel summary.
- A four-page Power BI report with DAX measures, slicers and page navigation: Landing Page, Executive Overview, Product & Customer, and Regional & Operations.

![Product and Customer page showing sales by category, sub-category and client segment, and the top customers](Screenshots/03-Product-Customer.png)

![Regional and Operations page showing orders and units over time, order volume by region and segment, and shipping time by ship mode and state](Screenshots/04-Regional-Operations.png)

## How the numbers were checked

- The raw sheet has 1,014 rows. Removing one blank row and seven exact duplicates leaves 1,006.
- Cleaning also fills 25 missing values and corrects 26 rows where the year disagreed with the order date.
- Rerunning the notebook's code reproduces every column of `Clean Sales data.xlsx`.
- The column mapping in `Sales Setup.sql` was tested with the workbook's 1,006 rows and matched my original table on all 27 loaded columns.
- Every query in `Sales Analysis.sql` ran in a test database, and the totals match the figures above.

## What the data cannot show

- Discount is zero in every row, so the effect of discounting cannot be studied.
- Net profit is sales minus purchasing cost. It does not include shipping, staff or overheads.
- `Sales Price` times `Quantity` does not always equal `Total Sales Amount`. I use the total.
- It does not explain why the South has a higher margin.

## How to run it

**Notebook.** It reads `Sales_Data.xlsx` from the repository root.

```bash
pip install -r requirements.txt
jupyter notebook Sales.ipynb
```

**SQL.** You need SQL Server 2016 SP1 or later.

1. Run `Sales Setup.sql`. It creates the `SalesIntelligence` database if it is missing, then the `dbo.SalesData` table and four views. It drops nothing.
2. Load `Clean Sales data.xlsx` using the import steps and column mapping at the top of that file.
3. Run `Sales Analysis.sql`.

**Report.** Open `Sales_Intelligence_Dashboard.pbix` in Power BI Desktop.

## Files

| File | What it is |
|---|---|
| [`Sales_Data.xlsx`](Sales_Data.xlsx) | Raw orders and a customer list |
| [`Clean Sales data.xlsx`](Clean%20Sales%20data.xlsx) | Cleaned orders, 1,006 rows |
| [`Sales.ipynb`](Sales.ipynb) | Cleaning and exploration |
| [`requirements.txt`](requirements.txt) | Python packages |
| [`Sales Setup.sql`](Sales%20Setup.sql) | Table, views and load steps |
| [`Sales Analysis.sql`](Sales%20Analysis.sql) | KPI and ranking queries |
| [`Sales_Analysis_Report.xlsx`](Sales_Analysis_Report.xlsx) | Excel summary |
| [`Sales_Intelligence_Dashboard.pbix`](Sales_Intelligence_Dashboard.pbix) | Power BI report |
| [`Screenshots/`](Screenshots/) | Images of the four report pages |

---

Built by [Omar Rezk](https://omarrez2.github.io) · [LinkedIn](https://www.linkedin.com/in/omar-rezk-70868b211/) · [More projects](https://omarrez2.github.io/projects/)
