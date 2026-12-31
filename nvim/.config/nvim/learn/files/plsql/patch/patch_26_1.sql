-- Release 26.1: usage @patch/patch_26_1.sql <schema code> <source schema>
@patch/dwh/order_channel.sql &1
@patch/ods/order_view.sql &1 &2
