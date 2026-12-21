-- Part 4. 판매 실적 분석용 데이터셋 구성과 검증
SET search_path TO 제약회사_제품판매_데이터, public;

-- 4-1. 판매 실적 분석용 뷰 생성
CREATE OR REPLACE VIEW base_sales AS
SELECT s.sale_id, s.sale_date, s.product_id, p.product_name, g.product_group_name,
       s.sales_dept_id, d.sales_dept_name, c.customer_name, c.customer_type,
       c.customer_region, s.sales_type, s.quantity, s.sale_amount, s.payment_status
FROM sales AS s
INNER JOIN products AS p ON p.product_id = s.product_id
INNER JOIN product_groups AS g ON g.product_group_id = p.product_group_id
INNER JOIN customers AS c ON c.customer_id = s.customer_id
INNER JOIN sales_departments AS d ON d.sales_dept_id = s.sales_dept_id
WHERE s.sale_date >= DATE '2025-04-01'
  AND s.sale_date < DATE '2025-07-01'
  AND s.sales_type <> '반품';

-- View 조회 및 정렬
SELECT *
FROM base_sales
ORDER BY sale_date, sale_id;

-- 검증 1. 결합 전 거래 건수 (동일 기간 및 반품 제외 조건)
SELECT COUNT(*) AS rows_before
FROM sales AS s
WHERE s.sale_date >= DATE '2025-04-01'
  AND s.sale_date < DATE '2025-07-01'
  AND s.sales_type <> '반품';

-- 검증 2. 결합 후 거래 건수
SELECT COUNT(*) AS rows_after FROM base_sales;

-- 검증 3. 전체 행 수와 고유 sale_id 개수 비교
SELECT COUNT(*) AS row_count,
       COUNT(DISTINCT sale_id) AS unique_sales,
       COUNT(*) - COUNT(DISTINCT sale_id) AS duplicate_rows
FROM base_sales;

-- 검증 4. 제품명, 제품군명, 거래처명, 영업부서명, 판매금액의 NULL 건수
SELECT COUNT(*) FILTER (WHERE product_name IS NULL) AS null_product,
       COUNT(*) FILTER (WHERE product_group_name IS NULL) AS null_product_group,
       COUNT(*) FILTER (WHERE customer_name IS NULL) AS null_customer,
       COUNT(*) FILTER (WHERE sales_dept_name IS NULL) AS null_department,
       COUNT(*) FILTER (WHERE sale_amount IS NULL) AS null_amount
FROM base_sales;

-- 검증 5. 동일 조건의 결합 전후 판매금액 합계 비교
WITH original AS (
    SELECT SUM(s.sale_amount) AS amount_before
    FROM sales AS s
    WHERE s.sale_date >= DATE '2025-04-01'
      AND s.sale_date < DATE '2025-07-01'
      AND s.sales_type <> '반품'
),
joined AS (
    SELECT SUM(sale_amount) AS amount_after FROM base_sales
)
SELECT amount_before, amount_after, amount_after - amount_before AS difference
FROM original CROSS JOIN joined;

-- 반품을 포함할 때 합계가 달라지는 이유를 확인한다.
SELECT COUNT(*) AS all_sales,
       COUNT(*) FILTER (WHERE s.sales_type = '반품') AS returns,
       SUM(s.sale_amount) FILTER (WHERE s.sales_type = '반품') AS return_amount,
       SUM(s.sale_amount) AS net_sales
FROM sales AS s
WHERE s.sale_date >= DATE '2025-04-01'
  AND s.sale_date < DATE '2025-07-01';

/* 4-1. 검증 및 결과 해석

1. 결합 키
sales의 product_id, customer_id, sales_dept_id는 각각 products, customers, sales_departments의 기본 키를 참조하는 외래 키다.
제품군은 products.product_group_id가 참조하는 product_groups.product_group_id로 연결했다.
각 거래가 참조하는 키마다 한 행만 대응하므로 거래 한 건을 한 행으로 유지할 수 있다.

2. INNER JOIN을 선택한 이유
부서별·제품별 실적을 분류하려면 각 거래에 대응하는 기준 정보가 필요해 INNER JOIN을 사용했다.
준비 단계에서 네 외래 키에 NOT NULL과 참조 무결성 제약을 적용했다. 결합 전후 건수와 금액도 대조했다.

3. 반품 제외 기준
이번 분석은 판매가 발생한 거래의 규모를 비교하므로 반품을 제외했다.
반품 3건은 합계가 -1,161,700원이다. 이를 포함하면 164,379,915원에서 반품을 차감한 순판매금액 163,218,215원이 된다.

4. 누락과 중복 검증
결합 전후 모두 140건이고 고유 sale_id도 140개이므로 누락되거나 중복된 거래는 없다.
다섯 검증 항목의 NULL은 각각 0건이며, 결합 전후 합계는 모두 164,379,915원으로 차이가 0원이다.
*/
