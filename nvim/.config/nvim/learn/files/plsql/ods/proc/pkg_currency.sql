create or replace package pkg_currency_&1 as
    function get_rate(p_from in varchar2, p_to in varchar2, p_at_date in date) return number;
    function convert_amount(p_amount in number, p_from in varchar2, p_to in varchar2, p_at_date in date) return number;
end pkg_currency_&1;
/

create or replace package body pkg_currency_&1 is

-- Latest known rate on or before the date; null when there is none
function get_rate(p_from in varchar2, p_to in varchar2, p_at_date in date) return number
is
    v_rate number;
begin
    if p_from = p_to then
        return 1;
    end if;
    select max(r.rate) keep (dense_rank last order by r.rate_date)
    into v_rate
    from w_exchange_rate r
    where r.cur_from = p_from
      and r.cur_to = p_to
      and r.rate_date <= p_at_date;
    return v_rate;
end get_rate;

function convert_amount(p_amount in number, p_from in varchar2, p_to in varchar2, p_at_date in date) return number
is
begin
    if p_amount is null or p_amount = 0 then
        return p_amount;
    end if;
    return round(p_amount * get_rate(p_from, p_to, p_at_date), 2);
end convert_amount;

end pkg_currency_&1;
/
