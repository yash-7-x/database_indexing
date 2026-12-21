
-- ============================================
-- DAY 10: DATABASE INDEXING AND B-TREES
-- Project: Database Fundamentals
-- Database: ecommerce_db
-- ============================================


-- STEP 1: CREATE A TEST TABLE

DROP TABLE IF EXISTS index_lab_orders;

CREATE TABLE index_lab_orders (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    status VARCHAR(30) NOT NULL,
    total_amount NUMERIC(10,2) NOT NULL,
    created_at TIMESTAMP NOT NULL
);


-- STEP 2: INSERT 100,000 SAMPLE RECORDS

INSERT INTO index_lab_orders (
    customer_id,
    status,
    total_amount,
    created_at
)
SELECT
    (random() * 999 + 1)::INTEGER,
    (ARRAY['pending', 'completed', 'cancelled'])
        [floor(random() * 3 + 1)::INTEGER],
    (random() * 10000)::NUMERIC(10,2),
    NOW() - (random() * INTERVAL '365 days')
FROM generate_series(1, 100000);


-- STEP 3: CHECK TOTAL RECORDS

SELECT COUNT(*) AS total_orders
FROM index_lab_orders;


-- STEP 4: TEST QUERY BEFORE INDEXING

-- PostgreSQL may use a Sequential Scan here.
-- A Sequential Scan checks rows in the table.

EXPLAIN ANALYZE
SELECT *
FROM index_lab_orders
WHERE customer_id = 500;


-- STEP 5: CREATE A SINGLE-COLUMN INDEX

CREATE INDEX idx_lab_customer_id
ON index_lab_orders(customer_id);

ANALYZE index_lab_orders;


-- STEP 6: TEST THE SAME QUERY AFTER INDEXING

EXPLAIN ANALYZE
SELECT *
FROM index_lab_orders
WHERE customer_id = 500;


-- STEP 7: CREATE A COMPOSITE INDEX

-- This index contains two columns:
-- customer_id and status.

CREATE INDEX idx_lab_customer_status
ON index_lab_orders(customer_id, status);

ANALYZE index_lab_orders;


-- STEP 8: TEST BOTH COLUMNS TOGETHER

EXPLAIN ANALYZE
SELECT *
FROM index_lab_orders
WHERE customer_id = 500
AND status = 'completed';


-- STEP 9: TEST ONLY THE FIRST COLUMN

-- The composite index can support this query.

EXPLAIN ANALYZE
SELECT *
FROM index_lab_orders
WHERE customer_id = 500;


-- STEP 10: TEST ONLY THE SECOND COLUMN

-- The composite index is generally not efficient
-- for a query filtering only on status.

EXPLAIN ANALYZE
SELECT *
FROM index_lab_orders
WHERE status = 'completed';


-- STEP 11: CREATE A DESCENDING DATE INDEX

CREATE INDEX idx_lab_created_at
ON index_lab_orders(created_at DESC);

ANALYZE index_lab_orders;


-- STEP 12: TEST SORTING PERFORMANCE

EXPLAIN ANALYZE
SELECT *
FROM index_lab_orders
ORDER BY created_at DESC
LIMIT 20;


-- STEP 13: VIEW ALL INDEXES ON THE TABLE

SELECT
    indexname,
    indexdef
FROM pg_indexes
WHERE tablename = 'index_lab_orders';


-- STEP 14: CHECK INDEX SIZE AND USAGE STATISTICS

SELECT
    indexrelname AS index_name,
    idx_scan AS number_of_scans,
    pg_size_pretty(
        pg_relation_size(indexrelid)
    ) AS index_size
FROM pg_stat_user_indexes
WHERE relname = 'index_lab_orders';


-- STEP 15: CHECK TABLE SIZE

SELECT
    pg_size_pretty(
        pg_total_relation_size('index_lab_orders')
    ) AS total_table_size;


-- ============================================
-- OPTIONAL CLEANUP
-- Run this only if you want to delete the lab.
-- ============================================

-- DROP TABLE IF EXISTS index_lab_orders;
