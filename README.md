# Amazon Product Performance Analysis

A look at how price, discount and customer rating relate across 1,465 Amazon product listings, and which products might need a quality check.

**Tools:** SQL (SQLite), Python (Pandas, Seaborn, NLTK), AWS S3, Tableau

## Findings

**Ratings barely change with price.** All three price tiers average between 4.07 and 4.10. Mid-range products have the biggest average discount.

| Price tier | Listings | Average rating | Average discount |
|---|---|---|---|
| Premium (₹2,000 and over) | 600 | 4.10 | 45.3% |
| Mid-range (₹500 to ₹1,999) | 647 | 4.10 | 52.4% |
| Budget (under ₹500) | 218 | 4.07 | 40.4% |

![Rating against price for the three largest categories](images/price_vs_rating.png)

**Computers & Accessories has the highest average rating of the three main categories**, at 4.15. Electronics averages 4.08 and Home & Kitchen 4.04.

**30 products are rated below 3.5 and discounted by 50% or more.** 14 are in Home & Kitchen, 11 in Electronics and 5 in Computers & Accessories. I would check these first for quality problems. The full list is in [`Q4_Problem_Stock_Analysis.csv`](data/Q4_Problem_Stock_Analysis.csv).

## Data

A public dataset of Amazon India listings, with prices in rupees. The 1,465 rows cover 1,351 unique products. There are no sales figures, so this project can't say anything about revenue. The number of ratings is only a rough sign of popularity.

## Method

1. Loaded the raw CSV into SQLite, and separately from AWS S3 into Pandas.
2. Converted prices, discounts and rating counts from text (such as "₹1,099") to numbers.
3. Used SQL to group products by category and price tier, and to find low-rated, heavily discounted products.
4. Charted prices, discounts and ratings in Python, and scored review sentiment with VADER.
5. Built a Tableau dashboard from the SQL results.

My first version of the SQL compared prices while they were still text, which put every product in the Premium tier. One listing also has a symbol instead of a rating, which SQL was counting as zero. The queries now use a cleaned view, and the figures above are the corrected ones.

## Files

- [`sql/`](sql): queries and the SQLite database
- [`notebook/`](notebook): Python analysis
- [`data/`](data): raw data and the four query results
- [`tableau/`](tableau): Tableau workbook

The notebook reads from my own S3 bucket. To run it yourself, set `s3_path` to `../data/amazon.csv`.
