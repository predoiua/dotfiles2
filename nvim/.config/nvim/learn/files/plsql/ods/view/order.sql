-- &1 schema code, &2 schema that owns the source tables
create or replace view v_order_&1 as
select
    o.order_code
  , o.customer_code
  , c.customer_name
  , o.order_date
  , o.order_status
  , o.cur_code
from
    &2..shop_order o
    join &2..shop_customer c on c.customer_code = o.customer_code
where
    o.is_deleted = 'N'
;

create or replace view v_order_line_&1 as
select
    l.order_code
  , l.line_no
  , l.product_code
  , l.quantity
  , l.unit_price
from
    &2..shop_order_line l
;

create or replace view vf_order_&1 as
with
order_amount as (
    select
        l.order_code
      , count(*)                      as line_count
      , sum(l.quantity * l.unit_price) as amount
    from v_order_line_&1 l
    group by l.order_code
)
, first_order as (
    select
        v.customer_code
      , min(v.order_date) as first_order_date
    from v_order_&1 v
    group by v.customer_code
)
select
    v.order_code
  , v.customer_code
  , v.customer_name
  , v.order_date
  , v.order_status
  , v.cur_code
  , a.line_count
  , a.amount
  , pkg_currency_&1..convert_amount(a.amount, v.cur_code, 'EUR', v.order_date) as amount_ref
  , case when v.order_date = f.first_order_date then 'Y' else 'N' end          as is_first_order
from v_order_&1 v
join order_amount a on a.order_code = v.order_code
join first_order f on f.customer_code = v.customer_code
;
