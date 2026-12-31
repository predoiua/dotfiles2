-- What the reports read
create or replace view wv_order_&1 as
with
ranked as (
    select
        o.*
      , row_number() over (partition by o.customer_code order by o.order_date desc) as recent_rank
      , sum(o.amount_ref) over (
            partition by o.customer_code
            order by o.order_date
            rows between unbounded preceding and current row
        ) as running_amount_ref
      , lag(o.order_date) over (partition by o.customer_code order by o.order_date) as previous_order_date
    from w_order_&1 o
    where o.order_status != 'X'
)
, customer_total as (
    select
        r.customer_code
      , count(*)          as order_count
      , sum(r.amount_ref) as total_amount_ref
    from ranked r
    group by r.customer_code
)
select
 r.ORDER_CODE
,r.CUSTOMER_CODE
,c.CUSTOMER_NAME
,c.COUNTRY_CODE
,r.ORDER_DATE
,r.ORDER_STATUS
,r.CUR_CODE
,r.LINE_COUNT
,r.AMOUNT
,r.AMOUNT_REF
,r.RUNNING_AMOUNT_REF
,r.ORDER_DATE - r.PREVIOUS_ORDER_DATE DAYS_SINCE_PREVIOUS
,nvl(r.IS_FIRST_ORDER, 'N') IS_FIRST_ORDER
,ct.ORDER_COUNT CUSTOMER_ORDER_COUNT
,round(100 * r.AMOUNT_REF / nullif(ct.TOTAL_AMOUNT_REF, 0), 1) CUSTOMER_SHARE_PCT
,case when r.RECENT_RANK = 1 then 'Y' else 'N' end IS_LATEST_ORDER
from ranked r
join customer_total ct on ct.customer_code = r.customer_code
left join w_customer_&1 c on c.customer_code = r.customer_code
;
