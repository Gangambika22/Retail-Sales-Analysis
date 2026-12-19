# Retail Sales Analysis

## 1. Project Overview
This project analyses retail sales data containing 1,000 records to identify sales trends, product performance, store performance, regional performance, and customer insights.

The project uses Python for data cleaning and exploratory data analysis, SQL Server for querying and analysis, and Power BI for interactive dashboard development.

## 2. Tools and Technologies
- Python
- Google Colab
- Pandas and NumPy
- Matplotlib and Seaborn
- SciPy
- Microsoft SQL Server
- Power BI Desktop
- GitHub

## 3. Project Workflow

### Python – Data Cleaning and EDA
- Checked and handled 50 missing values using median imputation.
- Checked duplicate records and validated data ranges.
- Identified potential revenue outliers and retained them after review.
- Created a Year_Month column for monthly analysis.
- Performed exploratory data analysis, statistical testing, and visualisation.

### SQL Server – Data Analysis
- Analysed overall sales performance.
- Compared revenue across products, categories, stores, and regions.
- Analysed monthly and yearly sales trends.
- Examined promotion, discount, customer age, and rating patterns.
- Used GROUP BY, HAVING, CASE, aggregate functions, subqueries, and CTEs.
- Applied window functions including RANK, DENSE_RANK, ROW_NUMBER, LAG, and LEAD.
- Performed ranking, conditional aggregation, and cumulative revenue analysis.

### Power BI – Dashboard Development
Created a two-page interactive dashboard.

**Page 1 – Sales Overview**
- Key performance indicators
- Revenue by product and category
- Revenue by region and store
- Monthly revenue trend
- Revenue by promotion

**Page 2 – Sales Analysis**
- Revenue gauge chart
- Store and region treemap
- Revenue by discount
- Revenue by customer age group

Additional features:
- Synchronized slicers
- Page navigation
- Reset Filters button

## 4. Key Business Insights
- Total revenue: 2,611,121.82
- Total units sold: 7,946
- Average revenue per record: 2,611.12
- Average customer rating: 3.72
- Average discount: 15.27%
- Laptop generated the highest product revenue: 1,048,998.24 (40.17%).
- Electronics contributed 87.19% of total revenue.
- North was the highest-revenue region: 739,284.49.
- Store_A generated the highest store revenue: 605,561.51.
- Revenue increased by 15.15% in 2025 compared with 2024.

*Note: Revenue figures are presented in the original dataset's units.*

## 5. Power BI Dashboard Preview

### Sales Overview
![Sales Overview](reports/sales%20overview.png)

### Sales Analysis
![Sales Analysis](reports/sales%20analysis.png)

## 6. Project Structure

```text
Retail_Sales_Analysis/
├── Data/
│   ├── raw/
│   └── cleaned/
├── Notebooks/
│   └── Retail_Sales_Analysis.ipynb
├── README.md
│   
├── reports/
├── PowerBi/
│   └── Retail_Sales_Analysis.pbix
├── Sql/
│   └── Retail_Sales_Analysis.sql
```

## 7. Conclusion
This project demonstrates an end-to-end data analysis workflow, from data cleaning and exploratory analysis to SQL-based business analysis and interactive Power BI reporting.
