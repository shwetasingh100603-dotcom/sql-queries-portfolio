# SQL Queries Portfolio

## Overview
Key SQL queries used for data analysis in Excel/Power BI/Tableau projects.

## Queries Included
- Top profitable states by sales  
- Sales breakdown by shipment mode  
- Customer segment performance  

## Example Query
```sql
-- Top 10 Profitable States
SELECT state, SUM(profit) as total_profit
FROM sales_data 
GROUP BY state 
ORDER BY total_profit DESC 
LIMIT 10;
