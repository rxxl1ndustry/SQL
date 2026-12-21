-- Part 1. 영업관리 대상 거래 조회
SET search_path TO 제약회사_제품판매_데이터, public;

-- 1-1. 2025년 2분기 반품 제외 50만 원 이상 거래
SELECT s.sale_id, s.sale_date, s.product_id, s.sales_dept_id,
       s.customer_id, s.sales_type, s.sale_amount, s.payment_status
FROM sales AS s
WHERE s.sale_date >= DATE '2025-04-01'
  AND s.sale_date < DATE '2025-07-01'
  AND s.sales_type <> '반품'
  AND s.sale_amount >= 500000
ORDER BY s.sale_amount DESC, s.sale_date DESC, s.sale_id;

-- 1-2. 심화 | BETWEEN으로 동일 기간 조회
SELECT s.sale_id, s.sale_date, s.product_id, s.sales_dept_id,
       s.customer_id, s.sales_type, s.sale_amount, s.payment_status
FROM sales AS s
WHERE s.sale_date BETWEEN DATE '2025-04-01' AND DATE '2025-06-30'
  AND s.sales_type <> '반품'
  AND s.sale_amount >= 500000
ORDER BY s.sale_amount DESC, s.sale_date DESC, s.sale_id;
-- sale_date는 DATE 형식이다. 두 방식 모두 거래 106건이 같은 순서로 조회된다.
