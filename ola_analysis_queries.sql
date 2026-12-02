-- OLA BENGALURU RIDE BOOKING AND REVENUE ANALYSIS
-- SQL analysis file for the Data Analytics for Managers using Python project
-- Database: SQLite
-- Expected source table: bookings (loaded from Bengaluru_Ola_cleaned.csv)
-- Note: booking_value is treated as a booking-value measure, not verified accounting revenue.

-- ------------------------------------------------------------
-- DATABASE SETUP (run after importing the CSV into SQLite)
-- ------------------------------------------------------------
-- Example Python setup used in the notebook:
-- import sqlite3, pandas as pd
-- conn = sqlite3.connect('ola_analysis.db')
-- df.to_sql('bookings', conn, if_exists='replace', index=False)

-- Create a customer lookup table for demonstrating JOIN operations.
-- This table is derived from distinct customer IDs in bookings and contains
-- no independent customer attributes.
DROP TABLE IF EXISTS customers;
CREATE TABLE customers AS
SELECT DISTINCT customer_id
FROM bookings;

-- Q1. What is the total number of bookings?
SELECT COUNT(*) AS total_bookings
FROM bookings;

-- Q2. How many bookings fall into each booking status?
SELECT booking_status, COUNT(*) AS total
FROM bookings
GROUP BY booking_status
ORDER BY total DESC;

-- Q3. What is the average booking value for each vehicle type?
SELECT vehicle_type,
       ROUND(AVG(booking_value), 2) AS average_booking_value
FROM bookings
WHERE booking_value IS NOT NULL
GROUP BY vehicle_type
ORDER BY average_booking_value DESC;

-- Q4. Which vehicle types have the highest number of successful bookings?
SELECT vehicle_type,
       COUNT(*) AS successful_bookings
FROM bookings
WHERE booking_status = 'Success'
GROUP BY vehicle_type
ORDER BY successful_bookings DESC;

-- Q5. What is the average ride distance by payment method?
SELECT payment_method,
       ROUND(AVG(ride_distance), 2) AS average_distance
FROM bookings
WHERE ride_distance IS NOT NULL
GROUP BY payment_method
ORDER BY average_distance DESC;

-- Q6. How many bookings occur in each hour of the day?
SELECT hour,
       COUNT(*) AS total_bookings
FROM bookings
GROUP BY hour
ORDER BY hour;

-- Q7. Which ten bookings have values above the overall average booking value?
SELECT booking_id, vehicle_type, booking_value
FROM bookings
WHERE booking_value > (
    SELECT AVG(booking_value)
    FROM bookings
)
ORDER BY booking_value DESC
LIMIT 10;

-- Q8. How many booking values are available and missing in the dataset?
SELECT COUNT(*) AS total_rows,
       COUNT(booking_value) AS available_values,
       COUNT(*) - COUNT(booking_value) AS missing_values
FROM bookings;

-- Q9. What is booking-value availability and average value by payment method?
SELECT payment_method,
       COUNT(*) AS total_bookings,
       COUNT(booking_value) AS available_booking_values,
       COUNT(*) - COUNT(booking_value) AS missing_booking_values,
       ROUND(AVG(booking_value), 2) AS average_booking_value
FROM bookings
GROUP BY payment_method
HAVING COUNT(*) > 100
ORDER BY average_booking_value DESC;

-- Q10. Which successful rides have a distance between 5 and 20 units?
SELECT booking_id, vehicle_type, ride_distance, booking_value
FROM bookings
WHERE booking_status = 'Success'
  AND ride_distance BETWEEN 5 AND 20
ORDER BY ride_distance DESC
LIMIT 20;

-- Q11. Demonstrates OR, IN and LIKE filters.
-- '%ash%' matches the payment-method text 'Cash'.
SELECT booking_id, booking_status, vehicle_type,
       payment_method, booking_value
FROM bookings
WHERE (booking_status = 'Success' OR booking_status = 'Incomplete')
  AND vehicle_type IN ('Auto', 'Mini', 'Bike')
  AND payment_method LIKE '%ash%'
ORDER BY booking_value DESC
LIMIT 20;

-- Q12. What are the total, average, minimum and maximum booking values by payment method?
-- Restricted to successful bookings with an available booking value.
SELECT payment_method,
       COUNT(*) AS total_successful_bookings,
       ROUND(SUM(booking_value), 2) AS total_booking_value,
       ROUND(AVG(booking_value), 2) AS average_booking_value,
       ROUND(MIN(booking_value), 2) AS minimum_booking_value,
       ROUND(MAX(booking_value), 2) AS maximum_booking_value
FROM bookings
WHERE booking_status = 'Success'
  AND booking_value IS NOT NULL
GROUP BY payment_method
ORDER BY total_booking_value DESC;

-- Q13. Which payment methods contain missing booking values?
SELECT payment_method,
       COUNT(*) AS missing_booking_value_records
FROM bookings
WHERE booking_value IS NULL
GROUP BY payment_method
ORDER BY missing_booking_value_records DESC;

-- Q14. Display missing booking values as 'Not Available' without changing source data.
SELECT booking_id,
       payment_method,
       booking_value,
       COALESCE(CAST(booking_value AS TEXT), 'Not Available')
           AS booking_value_display
FROM bookings
WHERE booking_value IS NULL
LIMIT 10;

-- ------------------------------------------------------------
-- JOIN ANALYSIS
-- ------------------------------------------------------------
-- INNER JOIN: return bookings whose customer ID appears in customers.
SELECT b.booking_id, b.customer_id, b.vehicle_type,
       b.booking_status, b.booking_value
FROM bookings AS b
INNER JOIN customers AS c
    ON b.customer_id = c.customer_id
LIMIT 10;

-- LEFT JOIN: retain all booking rows and show any matching customer ID.
SELECT b.booking_id, b.customer_id, b.vehicle_type,
       c.customer_id AS matched_customer
FROM bookings AS b
LEFT JOIN customers AS c
    ON b.customer_id = c.customer_id
LIMIT 10;

-- Count bookings without a matching customer ID.
SELECT COUNT(*) AS unmatched_bookings
FROM bookings AS b
LEFT JOIN customers AS c
    ON b.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- ------------------------------------------------------------
-- SQL-TO-PYTHON INTEGRATION QUERY
-- Load this result into Python with pandas.read_sql_query() and plot it.
-- ------------------------------------------------------------
SELECT vehicle_type,
       COUNT(*) AS total_bookings,
       ROUND(AVG(booking_value), 2) AS average_booking_value,
       ROUND(AVG(ride_distance), 2) AS average_ride_distance
FROM bookings
WHERE booking_status = 'Success'
GROUP BY vehicle_type
ORDER BY average_booking_value DESC;
