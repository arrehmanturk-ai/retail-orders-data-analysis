# 🛒 Retail Orders — End-to-End Data Analysis Project

A complete data pipeline and analysis project built on a real-world retail dataset.  
Raw CSV data is cleaned and engineered in Python, loaded into SQL Server, then analysed with SQL to extract actionable business insights.

---

## 📌 Project Overview

| Item | Detail |
|------|--------|
| **Dataset** | Retail Orders — [Kaggle](https://www.kaggle.com/datasets/ankitbansal06/retail-orders) |
| **Records** | 9,994 orders |
| **Period** | Jan 2022 – Dec 2023 |
| **Tools** | Python · Pandas · SQL Server · SQLAlchemy |
| **Analysis** | Revenue · Profit · Regional · Category · Discount Impact |

---

## 🗂️ Repository Structure

```
retail-orders-analysis/
│
├── data_processing.ipynb   # Python pipeline: clean → feature engineer → load to SQL
├── Data_Analysis.sql       # SQL queries: 8 business-focused analyses
├── orders.csv              # Raw dataset (download from Kaggle — see setup)
└── README.md
```

---

## 🔄 Data Pipeline (Python)

The Jupyter notebook `data_processing.ipynb` performs the following steps:

### 1. Load Raw Data
```python
df = pd.read_csv('orders.csv', na_values=['Not Available', 'unknown'])
```
- Treats `"Not Available"` and `"unknown"` in `Ship Mode` as `NaN`

### 2. Normalize Column Names
```python
df.columns = df.columns.str.lower().str.replace(' ', '_')
```

### 3. Feature Engineering
Three new columns are derived from the raw pricing data:

| Column | Formula |
|--------|---------|
| `discount` | `list_price × discount_percent × 0.01` |
| `sale_price` | `list_price − discount` |
| `profit` | `sale_price − cost_price` |

### 4. Type Casting
```python
df['order_date'] = pd.to_datetime(df['order_date'], format='%Y-%m-%d')
```

### 5. Drop Raw Columns
`cost_price`, `list_price`, `discount_percent` are dropped after engineering.

### 6. Load to SQL Server
```python
df.to_sql('df_orders', con=conn, index=False, if_exists='append')
```

---

## 🧱 SQL Table Schema

```sql
CREATE TABLE df_orders (
    order_id     INT PRIMARY KEY,
    order_date   DATE,
    ship_mode    VARCHAR(20),
    segment      VARCHAR(20),
    country      VARCHAR(20),
    city         VARCHAR(20),
    state        VARCHAR(20),
    postal_code  VARCHAR(20),
    region       VARCHAR(20),
    category     VARCHAR(20),
    sub_category VARCHAR(20),
    product_id   VARCHAR(50),
    quantity     INT,
    discount     DECIMAL(7,2),
    sale_price   DECIMAL(7,2),
    profit       DECIMAL(7,2)
);
```

---

## 📊 SQL Analyses (`Data_Analysis.sql`)

| # | Query | Business Question |
|---|-------|------------------|
| 1 | Top 20 Revenue Products | Which products drive the most sales? |
| 2 | Top 10 Products per Region | What sells best in each region? |
| 3 | Region-wise Sales & Profit | Which regions are most profitable? |
| 4 | Category & Sub-Category Performance | Which product lines have the best margins? |
| 5 | Discount Impact on Profit | Does discounting help or hurt profit? |
| 6 | Monthly Sales Trend (YoY) | How does performance change month over month? |
| 7 | Segment-wise Performance | Who are the most valuable customer segments? |
| 8 | Ship Mode Usage & Profitability | Which shipping methods are most used/profitable? |

### Sample — Region-wise Analysis
```sql
SELECT
    region,
    SUM(sale_price)  AS total_sales,
    SUM(profit)      AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(sale_price), 0) * 100, 2) AS profit_margin_pct
FROM df_orders
GROUP BY region
ORDER BY total_profit DESC;
```

### Sample — Top 10 Products per Region (Window Function)
```sql
WITH cte AS (
    SELECT region, product_id, SUM(sale_price) AS sales
    FROM df_orders
    GROUP BY region, product_id
)
SELECT * FROM (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY region ORDER BY sales DESC) AS rn
    FROM cte
) ranked
WHERE rn <= 10;
```

---

## 🚀 Getting Started

### Prerequisites
- Python 3.8+
- SQL Server (local or remote) with ODBC Driver 17
- Kaggle API token (`~/.kaggle/kaggle.json`)

### Setup

**1. Clone the repository**
```bash
git clone https://github.com/YOUR_USERNAME/retail-orders-analysis.git
cd retail-orders-analysis
```

**2. Install Python dependencies**
```bash
pip install pandas sqlalchemy pyodbc kaggle
```

**3. Download the dataset**
```bash
kaggle datasets download ankitbansal06/retail-orders -f orders.csv
unzip orders.csv.zip
```
Or download manually from [Kaggle](https://www.kaggle.com/datasets/ankitbansal06/retail-orders) and place `orders.csv` in the project root.

**4. Create the SQL table**  
Run the `CREATE TABLE` statement at the top of `Data_Analysis.sql` in SQL Server Management Studio (SSMS).

**5. Run the notebook**  
Open `data_processing.ipynb`, update the connection string with your SQL Server name:
```python
engine = sal.create_engine(
    'mssql://YOUR_SERVER_NAME/master?driver=ODBC+DRIVER+17+FOR+SQL+SERVER'
)
```
Then run all cells.

**6. Run the SQL queries**  
Open `Data_Analysis.sql` in SSMS and run individual queries to explore insights.

---

## 📁 Dataset Details

| Column | Description |
|--------|-------------|
| `order_id` | Unique order identifier |
| `order_date` | Date the order was placed |
| `ship_mode` | Shipping method (Standard Class, Second Class, etc.) |
| `segment` | Customer segment (Consumer, Corporate, Home Office) |
| `country` / `city` / `state` | Location fields |
| `region` | US region (East, West, Central, South) |
| `category` | Product category (Furniture, Office Supplies, Technology) |
| `sub_category` | Product sub-category |
| `product_id` | Product SKU |
| `quantity` | Units ordered |
| `discount` | Discount amount (derived) |
| `sale_price` | Final sale price after discount (derived) |
| `profit` | Profit per order (derived) |

---

## 🛠️ Tech Stack

![Python](https://img.shields.io/badge/Python-3.8+-blue?logo=python)
![Pandas](https://img.shields.io/badge/Pandas-Data%20Processing-150458?logo=pandas)
![SQL Server](https://img.shields.io/badge/SQL%20Server-Database-CC2927?logo=microsoftsqlserver)
![Jupyter](https://img.shields.io/badge/Jupyter-Notebook-F37626?logo=jupyter)

---

## 📬 Contact

Feel free to open an issue or reach out via GitHub if you have questions or suggestions!
