create or replace type t_order_&1 force as object (
    order_code      number(12) -- pk
  , customer_code   number(12)
  , order_date      date
  , order_status    char(1)
  , cur_code        char(3)
  , line_count      number
  , amount          number
  , amount_ref      number
  , is_first_order  char(1)
  , constructor function t_order_&1 return self as result
);
/

create or replace type body t_order_&1 is
    constructor function t_order_&1 return self as result is
    begin
        return;
    end;
end;
/

create or replace package pkg_order_&1 as
    function get_order(p_order_code in number) return t_order_&1;
    procedure insert_order(p_order in t_order_&1);
    procedure process_order_in;
end pkg_order_&1;
/

create or replace package body pkg_order_&1 is

c_source constant varchar2(30) := 'pkg_order';

function get_order(p_order_code in number) return t_order_&1
is
    v_order t_order_&1 := t_order_&1();
begin
    select
        f.order_code
      , f.customer_code
      , f.order_date
      , f.order_status
      , f.cur_code
      , f.line_count
      , f.amount
      , f.amount_ref
      , f.is_first_order
    into
        v_order.order_code
      , v_order.customer_code
      , v_order.order_date
      , v_order.order_status
      , v_order.cur_code
      , v_order.line_count
      , v_order.amount
      , v_order.amount_ref
      , v_order.is_first_order
    from vf_order_&1 f
    where f.order_code = p_order_code;
    return v_order;
exception
    when no_data_found then
        return null;
end get_order;

procedure insert_order(p_order in t_order_&1) is
begin
    delete from w_order_&1 where order_code = p_order.order_code;
    insert into w_order_&1 (
        order_code
      , customer_code
      , order_date
      , order_status
      , cur_code
      , line_count
      , amount
      , amount_ref
      , is_first_order
    ) values (
        p_order.order_code
      , p_order.customer_code
      , p_order.order_date
      , p_order.order_status
      , p_order.cur_code
      , p_order.line_count
      , p_order.amount
      , p_order.amount_ref
      , p_order.is_first_order
    );
end insert_order;

procedure set_status(p_order_code in number, p_status in varchar2, p_message in varchar2 default null) is
begin
    update order_in_&1
    set status = p_status
      , message = substr(p_message, 1, 500)
    where order_code = p_order_code;
end set_status;

-- One bad order is marked as an error and does not stop the rest
procedure process_order_in is
    v_order t_order_&1;
begin
    for rec in (select order_code from order_in_&1 where status = 'N' order by order_code) loop
        begin
            v_order := get_order(rec.order_code);
            if v_order is not null then
                insert_order(v_order);
            end if;
            set_status(rec.order_code, 'D');
        exception
            when others then
                set_status(rec.order_code, 'E', sqlerrm);
                pkg_log.error(c_source, 'order ' || rec.order_code || ': ' || sqlerrm);
        end;
        commit;
    end loop;
    pkg_log.info(c_source, 'orders processed');
end process_order_in;

end pkg_order_&1;
/
