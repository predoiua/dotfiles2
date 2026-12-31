create table w_exchange_rate (
    cur_from  char(3) not null
  , cur_to    char(3) not null
  , rate_date date not null
  , rate      number not null
  , constraint pk_w_exchange_rate primary key (cur_from, cur_to, rate_date)
);

create table etl_log (
    log_level  varchar2(10)
  , source     varchar2(100)
  , text       varchar2(4000)
  , created_on date
);
