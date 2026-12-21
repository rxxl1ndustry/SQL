-- Part 5. 개별 거래와 부서 평균 비교
SET search_path TO 제약회사_제품판매_데이터, public;

-- 5-1. 개별 거래의 영업부서 평균 대비 판매 실적 분석
WITH dept_stats AS (
    SELECT sale_id, sale_date, sales_dept_id, sales_dept_name, product_name, sale_amount,
           AVG(sale_amount) OVER (PARTITION BY sales_dept_id) AS dept_avg_sales,
           SUM(sale_amount) OVER (PARTITION BY sales_dept_id) AS dept_total_sales
    FROM base_sales
)
SELECT sale_id, sale_date, sales_dept_name, product_name, sale_amount,
       ROUND(dept_avg_sales, 2) AS dept_avg_sales,
       dept_total_sales,
       ROUND(sale_amount - dept_avg_sales, 2) AS sales_diff,
       ROUND(100.0 * sale_amount / NULLIF(dept_total_sales, 0), 2) AS sales_ratio,
       CASE
           WHEN sale_amount > dept_avg_sales THEN '평균 초과'
           WHEN sale_amount = dept_avg_sales THEN '평균 동일'
           WHEN sale_amount < dept_avg_sales THEN '평균 미만'
       END AS sales_level
FROM dept_stats
ORDER BY sales_dept_id, sale_amount DESC, sale_id;

-- 분석 결과와 base_sales의 행 수 비교
WITH dept_stats AS (
    SELECT sale_id, sale_date, sales_dept_id, sales_dept_name, product_name, sale_amount,
           AVG(sale_amount) OVER (PARTITION BY sales_dept_id) AS dept_avg_sales,
           SUM(sale_amount) OVER (PARTITION BY sales_dept_id) AS dept_total_sales
    FROM base_sales
),
analysis AS (
    SELECT sale_id, sale_date, sales_dept_name, product_name, sale_amount,
           ROUND(dept_avg_sales, 2) AS dept_avg_sales,
           dept_total_sales,
           ROUND(sale_amount - dept_avg_sales, 2) AS sales_diff,
           ROUND(100.0 * sale_amount / NULLIF(dept_total_sales, 0), 2) AS sales_ratio,
           CASE
               WHEN sale_amount > dept_avg_sales THEN '평균 초과'
               WHEN sale_amount = dept_avg_sales THEN '평균 동일'
               WHEN sale_amount < dept_avg_sales THEN '평균 미만'
           END AS sales_level
    FROM dept_stats
)
SELECT (SELECT COUNT(*) FROM base_sales) AS base_rows,
       COUNT(*) AS analysis_rows,
       COUNT(DISTINCT sale_id) AS unique_sales,
       COUNT(*) = (SELECT COUNT(*) FROM base_sales) AS same_count
FROM analysis;
-- 원본 View와 분석 결과가 모두 140행이고 고유 거래도 140건이다.

-- 부서별 거래 건수와 두 지표의 순위 비교
SELECT sales_dept_name, COUNT(*) AS transaction_count,
       ROUND(AVG(sale_amount), 2) AS avg_amount,
       SUM(sale_amount) AS total_amount,
       RANK() OVER (ORDER BY AVG(sale_amount) DESC) AS avg_rank,
       RANK() OVER (ORDER BY SUM(sale_amount) DESC) AS total_rank
FROM base_sales
GROUP BY sales_dept_id, sales_dept_name
ORDER BY avg_rank, sales_dept_id;

-- 충청영업팀에서 비중이 가장 높은 거래가 건당 평균에 미치는 영향
WITH dept_sales AS (
    SELECT sale_id, product_name, sale_amount,
           SUM(sale_amount) OVER () AS total,
           COUNT(*) OVER () AS cnt
    FROM base_sales
    WHERE sales_dept_id = 'D05'
)
SELECT sale_id, product_name, sale_amount, total AS dept_total_sales,
       ROUND(100.0 * sale_amount / NULLIF(total, 0), 2) AS sales_ratio,
       ROUND(total::numeric / cnt, 2) AS avg_all,
       ROUND((total - sale_amount)::numeric / NULLIF(cnt - 1, 0), 2) AS avg_without_sale
FROM dept_sales
ORDER BY sale_amount DESC, sale_id
LIMIT 1;

/* 5-1. 검증 및 결과 해석

1. 건당 평균의 최댓값과 최솟값
거래 한 건당 판매금액은 충청영업팀이 평균 1,560,650.13원으로 가장 높고 강원영업팀이 618,447.81원으로 가장 낮다.

2. 충청영업팀에서 비중이 가장 높은 거래
충청영업팀의 최대 거래는 인펙트주 판매 건(S20250315)이다.
4,074,000원 한 건이 부서 전체 23,409,752원의 17.40%를 차지한다. 이 거래를 제외한 14건의 평균은 1,381,125.14원으로, 부서 평균보다 약 18만 원 낮다.

3. 건당 평균과 총판매금액의 순위 차이
건당 평균 1위인 충청영업팀은 15건을 판매해 총액 5위였다. 총액 1위인 호남영업팀은 26건에서 34,490,967원을 기록했다.
호남영업팀은 건당 평균이 1,326,575.65원으로 더 낮았지만 거래가 11건 더 많아 총액에서 앞섰다.

4. 성과 평가의 한계
소수의 대형 거래가 평균을 끌어올릴 수 있고, 총액은 담당 시장 규모와 거래처 수의 영향을 받는다.
미결제 거래도 포함되므로 목표 달성률, 대금 회수율과 제품별 이익률을 함께 봐야 부서 성과를 비교할 수 있다.
*/
