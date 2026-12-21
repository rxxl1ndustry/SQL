-- Part 3. 전체 평균을 초과한 거래 분석
SET search_path TO 제약회사_제품판매_데이터, public;

-- 3-1. 같은 분기 반품 제외 거래의 평균을 기준으로 선별
SELECT s.sale_id, s.sale_date, p.product_name,
       c.customer_name, c.customer_type, c.customer_region,
       s.sales_type, s.quantity, s.sale_amount, s.payment_status
FROM sales AS s
JOIN products AS p ON p.product_id = s.product_id
JOIN customers AS c ON c.customer_id = s.customer_id
WHERE s.sale_date >= DATE '2025-04-01'
  AND s.sale_date < DATE '2025-07-01'
  AND s.sales_type <> '반품'
  AND s.sale_amount > (
      SELECT AVG(a.sale_amount)
      FROM sales AS a
      WHERE a.sale_date >= DATE '2025-04-01'
        AND a.sale_date < DATE '2025-07-01'
        AND a.sales_type <> '반품'
  )
ORDER BY s.sale_amount DESC, s.sale_date DESC, s.sale_id;

-- 3-2. 심화 | 전체 평균과 거래별 차이
-- 비교에는 원래 평균을 사용하고, 출력할 때만 반올림한다.
WITH quarter_sales AS (
    SELECT s.sale_id, s.sale_date, s.product_id, s.customer_id, s.sales_type,
           s.quantity, s.sale_amount, s.payment_status
    FROM sales AS s
    WHERE s.sale_date >= DATE '2025-04-01'
      AND s.sale_date < DATE '2025-07-01'
      AND s.sales_type <> '반품'
),
benchmark AS (
    SELECT AVG(sale_amount) AS avg_amount FROM quarter_sales
)
SELECT s.sale_id, s.sale_date, p.product_name,
       c.customer_name, c.customer_type, c.customer_region,
       s.sales_type, s.quantity, s.sale_amount, s.payment_status,
       ROUND(b.avg_amount, 2) AS avg_sale_amount,
       ROUND(s.sale_amount - b.avg_amount, 2) AS difference_from_avg
FROM quarter_sales AS s
JOIN products AS p ON p.product_id = s.product_id
JOIN customers AS c ON c.customer_id = s.customer_id
CROSS JOIN benchmark AS b
WHERE s.sale_amount > b.avg_amount
ORDER BY s.sale_amount DESC, s.sale_date DESC, s.sale_id;
-- 평균은 1,174,142.25원이다. 3-1과 3-2의 거래 60건과 정렬 순서가 일치한다.
