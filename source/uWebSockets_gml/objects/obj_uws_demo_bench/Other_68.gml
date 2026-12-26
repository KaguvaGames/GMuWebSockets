/// GameMaker's own WebSocket server: connections and data
var _type = async_load[? "type"];
if (_type == network_type_connect)
{
    array_push(gm_socks, async_load[? "socket"]);
}
else if (_type == network_type_disconnect)
{
    var _at = array_get_index(gm_socks, async_load[? "socket"]);
    if (_at >= 0) array_delete(gm_socks, _at, 1);
}
else if (_type == network_type_data)
{
    var _n = async_load[? "size"];
    if (ctx.smode == "echo") network_send_raw(async_load[? "id"], async_load[? "buffer"], _n);
    else ctx.srv_bytes += _n;
}
