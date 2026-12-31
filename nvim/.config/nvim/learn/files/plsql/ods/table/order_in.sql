-- Orders waiting to be processed for a schema
create table order_in_&1 (
    order_code number(12) not null
  , status     char(1) default 'N' not null -- N new, D done, E error
  , message    varchar2(500 char)
  , created_on date default sysdate not null
  , constraint pk_order_in_&1 primary key (order_code)
);
