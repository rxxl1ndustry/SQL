-- Part 2. 제품 및 영업부서별 판매 실적 집계와 비교
SET search_path TO 제약회사_제품판매_데이터, public;

-- 2-1. 제품별 실적
SELECT p.product_id, p.product_name,
       COUNT(*) AS transaction_count,
       SUM(s.quantity) AS total_quantity,
       SUM(s.sale_amount) AS total_sales_amount,
       ROUND(AVG(s.sale_amount), 2) AS avg_sales_amount
FROM sales AS s
JOIN products AS p ON p.product_id = s.product_id
WHERE s.sale_date >= DATE '2025-04-01'
  AND s.sale_date < DATE '2025-07-01'
  AND s.sales_type <> '반품'
GROUP BY p.product_id, p.product_name
ORDER BY total_sales_amount DESC, p.product_id;

-- 2-2. 영업부서별 실적
SELECT d.sales_dept_id, d.sales_dept_name, d.sales_region,
       COUNT(*) AS transaction_count,
       SUM(s.quantity) AS total_quantity,
       SUM(s.sale_amount) AS total_sales_amount,
       ROUND(AVG(s.sale_amount), 2) AS avg_sales_amount
FROM sales AS s
JOIN sales_departments AS d ON d.sales_dept_id = s.sales_dept_id
WHERE s.sale_date >= DATE '2025-04-01'
  AND s.sale_date < DATE '2025-07-01'
  AND s.sales_type <> '반품'
GROUP BY d.sales_dept_id, d.sales_dept_name, d.sales_region
ORDER BY total_sales_amount DESC, d.sales_dept_id;

-- 2-3. 제품과 영업부서의 실적 차이
/*
제품별 총판매금액은 리피다운정 20mg이 17,145,700원으로 가장 높았고, 최하위 코프릴시럽(498,569원)과 16,647,131원 차이가 났다.
리피다운정 20mg은 코프릴시럽보다 거래가 많고(9건 대 2건) 건당 평균도 높아(1,905,077.78원 대 249,284.50원) 두 요인이 모두 격차를 키웠다.
부서별로는 호남영업팀이 34,490,967원으로 1위였고, 강원영업팀은 9,895,165원으로 가장 낮아 두 팀의 차이는 24,595,802원이었다.
호남영업팀은 26건으로 강원영업팀보다 10건 더 거래했고, 건당 평균도 1,326,575.65원으로 강원영업팀의 618,447.81원보다 두 배 이상 높았다.

*/

-- 2-4. 심화 | 분기 총판매금액이 3천만 원 이상인 부서
SELECT d.sales_dept_id, d.sales_dept_name, d.sales_region,
       COUNT(*) AS transaction_count,
       SUM(s.quantity) AS total_quantity,
       SUM(s.sale_amount) AS total_sales_amount,
       ROUND(AVG(s.sale_amount), 2) AS avg_sales_amount
FROM sales AS s
JOIN sales_departments AS d ON d.sales_dept_id = s.sales_dept_id
WHERE s.sale_date >= DATE '2025-04-01'
  AND s.sale_date < DATE '2025-07-01'
  AND s.sales_type <> '반품'
GROUP BY d.sales_dept_id, d.sales_dept_name, d.sales_region
HAVING SUM(s.sale_amount) >= 30000000
ORDER BY total_sales_amount DESC, d.sales_dept_id;
