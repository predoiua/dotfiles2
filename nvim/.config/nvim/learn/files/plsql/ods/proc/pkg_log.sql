create or replace package pkg_log as
    procedure info(p_source in varchar2, p_text in varchar2);
    procedure error(p_source in varchar2, p_text in varchar2);
end pkg_log;
/

create or replace package body pkg_log is

procedure write_log(p_level in varchar2, p_source in varchar2, p_text in varchar2) is
    pragma autonomous_transaction; -- the log stays even if the caller rolls back
begin
    insert into etl_log (log_level, source, text, created_on)
    values (p_level, p_source, substr(p_text, 1, 4000), sysdate);
    commit;
end write_log;

procedure info(p_source in varchar2, p_text in varchar2) is
begin
    write_log('INFO', p_source, p_text);
end info;

procedure error(p_source in varchar2, p_text in varchar2) is
begin
    write_log('ERROR', p_source, p_text);
end error;

end pkg_log;
/
