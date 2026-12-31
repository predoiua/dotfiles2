#!/bin/bash -eu
# Practice file: read and navigate it, there is no database behind it.
p_sch_code=$1
p_sch_name=${2:-SHOP_${p_sch_code}}

# Warehouse tables and views
sqlplus "$p_conn_dwh" <<FIN
  whenever sqlerror exit failure
  @dwh/order/w_exchange_rate.sql
  @dwh/order/order.sql           $p_sch_code
  @dwh/order/w.sql               $p_sch_code
FIN

# Source side: tables, packages, then the views that use them
sqlplus "$p_conn_ods" <<FIN
  whenever sqlerror exit failure
  @ods/table/order_in.sql        $p_sch_code
  @ods/proc/pkg_log.sql
  @ods/proc/pkg_currency.sql     $p_sch_code
  @ods/view/order.sql            $p_sch_code $p_sch_name
  @ods/proc/pkg_order.sql        $p_sch_code
FIN
