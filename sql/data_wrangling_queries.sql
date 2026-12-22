-- Amazon Product Performance Analysis (SQLite)
-- Prices, discounts and review counts are stored as text (e.g. '₹1,099', '64%'),
-- so this view converts them to numbers before any comparison or total.

DROP VIEW IF EXISTS products_clean;
CREATE VIEW products_clean AS
SELECT
    product_id,
    product_name,
    SUBSTR(category, 1, INSTR(category, '|') - 1) AS top_category,
    CAST(REPLACE(REPLACE(discounted_price, '₹', ''), ',', '') AS REAL) AS discounted_price,
    CAST(REPLACE(REPLACE(actual_price, '₹', ''), ',', '') AS REAL) AS actual_price,
    CAST(REPLACE(discount_percentage, '%', '') AS REAL) AS discount_percentage,
    CAST(NULLIF(rating, '|') AS REAL) AS rating,  -- one listing has '|' instead of a rating
    CAST(REPLACE(rating_count, ',', '') AS INTEGER) AS rating_count
FROM products_reviews;

-- Q1: Category summary.
-- Total_List_Value adds up listed prices. It is not revenue: the data has no units sold.
SELECT
    top_category AS Top_Category,
    COUNT(*) AS Total_Products,
    ROUND(SUM(discounted_price), 0) AS Total_List_Value,
    ROUND(AVG(rating), 2) AS Average_Rating,
    SUM(rating_count) AS Total_Reviews
FROM products_clean
GROUP BY top_category
HAVING COUNT(*) > 5
ORDER BY Total_List_Value DESC;

-- Q2: Price tiers
SELECT
    CASE
        WHEN actual_price >= 2000 THEN '1. Premium (2000+)'
        WHEN actual_price >= 500 THEN '2. Mid-Range (500-1999)'
        ELSE '3. Budget (<500)'
    END AS Price_Tier,
    COUNT(*) AS Products_in_Tier,
    ROUND(AVG(rating), 2) AS Avg_Rating_in_Tier,
    ROUND(AVG(discount_percentage), 2) AS Avg_Discount_Percent
FROM products_clean
GROUP BY Price_Tier
ORDER BY Price_Tier;

-- Q3: Ten most reviewed products
SELECT product_name, top_category AS Top_Category, rating, rating_count, discounted_price, actual_price
FROM products_clean
ORDER BY rating_count DESC
LIMIT 10;

-- Q4: Low-rated products sold at a discount of 50% or more
SELECT DISTINCT product_name, top_category AS Top_Category, rating, rating_count, discount_percentage, actual_price
FROM products_clean
WHERE rating < 3.5
  AND discount_percentage >= 50
ORDER BY rating ASC, discount_percentage DESC;
