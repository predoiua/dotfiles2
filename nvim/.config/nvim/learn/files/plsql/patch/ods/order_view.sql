-- Adds the sales channel. Is anything lost compared with ods/view/order.sql?
create or replace view v_order_&1 as
select
    o.order_code
  , o.customer_code
  , c.customer_name
  , o.order_date
  , o.order_status
  , o.cur_code
  , o.channel_code
from
    &2..shop_order o
    join &2..shop_customer c on c.customer_code = o.customer_code
;
