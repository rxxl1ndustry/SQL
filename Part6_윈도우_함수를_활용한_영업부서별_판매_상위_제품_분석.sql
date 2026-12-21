-- Part 6. 영업부서별 상위 제품 분석
SET search_path TO 제약회사_제품판매_데이터, public;

-- 6-1. 영업부서별 판매 상위 제품 분석
WITH product_totals AS (
    SELECT sales_dept_id, sales_dept_name, product_id, product_name,
           SUM(sale_amount) AS product_sales
    FROM base_sales
    GROUP BY sales_dept_id, sales_dept_name, product_id, product_name
),
ranked AS (
    SELECT sales_dept_id, sales_dept_name, product_id, product_name, product_sales,
           DENSE_RANK() OVER (
               PARTITION BY sales_dept_id ORDER BY product_sales DESC
           ) AS product_rank,
           SUM(product_sales) OVER (PARTITION BY sales_dept_id) AS dept_total
    FROM product_totals
)
SELECT sales_dept_id, sales_dept_name, product_id, product_name, product_sales, product_rank,
       ROUND(100.0 * product_sales / NULLIF(dept_total, 0), 2) AS product_sales_ratio
FROM ranked
WHERE product_rank <= 3
ORDER BY sales_dept_id, product_rank, product_id;

-- 두 개 이상 부서에서 3위 안에 든 제품
WITH product_totals AS (
    SELECT sales_dept_id, sales_dept_name, product_id, product_name,
           SUM(sale_amount) AS product_sales
    FROM base_sales
    GROUP BY sales_dept_id, sales_dept_name, product_id, product_name
),
ranked AS (
    SELECT sales_dept_id, sales_dept_name, product_id, product_name, product_sales,
           DENSE_RANK() OVER (
               PARTITION BY sales_dept_id ORDER BY product_sales DESC
           ) AS product_rank,
           SUM(product_sales) OVER (PARTITION BY sales_dept_id) AS dept_total
    FROM product_totals
)
SELECT product_id, product_name, COUNT(*) AS top3_departments,
       COUNT(*) FILTER (WHERE product_rank = 1) AS first_places,
       STRING_AGG(sales_dept_name || ' ' || product_rank || '위', ', '
                  ORDER BY product_rank, sales_dept_id) AS department_ranks
FROM ranked
WHERE product_rank <= 3
GROUP BY product_id, product_name
HAVING COUNT(*) >= 2
ORDER BY top3_departments DESC, product_id;

-- 상위 제품이 몇 건의 거래로 매출을 올렸는지 확인한다.
SELECT sales_dept_id, sales_dept_name, product_id, product_name,
       COUNT(*) AS transaction_count, SUM(sale_amount) AS product_sales
FROM base_sales
WHERE product_id IN ('P004', 'P020')
GROUP BY sales_dept_id, sales_dept_name, product_id, product_name
ORDER BY product_id, sales_dept_id;

/* 6-1. 검증 및 결과 해석

1. 부서별 1위 제품과 판매금액 및 비중
수도권병원1팀   인펙트주             3,455,625원  (13.81%)
수도권병원2팀   프로바이오캡슐       2,995,655원  (24.28%)
영남영업팀      글루코밸런스정       6,620,504원  (20.64%)
호남영업팀      인펙트주             4,092,915원  (11.87%)
충청영업팀      인펙트주             4,074,000원  (17.40%)
강원영업팀      리피다운정 20mg      1,887,600원  (19.08%)
온라인사업팀    리피다운정 20mg      7,622,472원  (28.08%)

2. 여러 부서의 상위권에 오른 제품
리피다운정 20mg은 강원·온라인에서 1위, 영남에서 2위, 호남에서 3위로 4개 부서의 상위권에 들었다.
온라인사업팀에서는 4건을 합쳐 1위에 올랐다. 반면 인펙트주는 수도권병원1팀·호남·충청에서 각각 한 건으로 1위를 기록했다.
인펙트주의 높은 순위가 반복 주문으로 이어지는지는 다음 분기 거래 빈도와 함께 확인할 필요가 있다.
브레스온흡입액도 수도권병원2팀과 강원영업팀에서 각각 2위를 기록했다.

3. 1위 제품에 대한 의존도
온라인사업팀은 총 27,143,482원 중 리피다운정 20mg이 7,622,472원(28.08%)으로, 1위 제품 비중이 가장 높다.
한 제품이 매출의 4분의 1 이상을 차지하므로 해당 제품의 공급 차질이나 수요 감소가 팀 실적에 미치는 영향이 클 수 있다.

4. 수익성 판단에 필요한 정보
판매금액만으로 수익성을 판단할 수 없다. 판매수량과 단위당 원가로 매출원가를 계산하고,
할인이 반영된 판매금액에서 매출원가와 물류비·판촉비·판매수수료 등을 차감해 제품별 이익과 이익률을 비교해야 한다.
*/
