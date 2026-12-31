create table w_order_&1 (
    order_code     number(12) not null
  , customer_code  number(12)
  , order_date     date
  , order_status   char(1)
  , cur_code       char(3)
  , line_count     number
  , amount         number
  , amount_ref     number
  , is_first_order char(1)
  , constraint pk_w_order_&1 primary key (order_code)
);

create table w_customer_&1 (
    customer_code number(12) not null
  , customer_name varchar2(200 char)
  , country_code  char(2)
  , constraint pk_w_customer_&1 primary key (customer_code)
);
