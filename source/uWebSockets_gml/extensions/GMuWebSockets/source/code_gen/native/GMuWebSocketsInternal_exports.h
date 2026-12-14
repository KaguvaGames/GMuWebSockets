// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMuWebSockets_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMuWebSockets_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__uws_get_version();
GMEXPORT char* __EXT_NATIVE__uws_last_error();
GMEXPORT double __EXT_NATIVE__uws_shutdown();
GMEXPORT double __EXT_NATIVE__uws_get_stats(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__uws_server_listen(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__uws_http_listen(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__uws_server_on_request(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__uws_server_close(double server);
GMEXPORT double __EXT_NATIVE__uws_server_get_port(double server);
GMEXPORT double __EXT_NATIVE__uws_server_get_connection_count(double server);
GMEXPORT double __EXT_NATIVE__uws_server_broadcast(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__uws_server_broadcast_text(double server, char* text);
GMEXPORT double __EXT_NATIVE__uws_subscribe(double connection, char* topic);
GMEXPORT double __EXT_NATIVE__uws_unsubscribe(double connection, char* topic);
GMEXPORT double __EXT_NATIVE__uws_is_subscribed(double connection, char* topic);
GMEXPORT double __EXT_NATIVE__uws_server_publish(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__uws_server_publish_text(double server, char* topic, char* text);
GMEXPORT double __EXT_NATIVE__uws_server_get_subscriber_count(double server, char* topic);
GMEXPORT double __EXT_NATIVE__uws_client_connect(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__uws_send(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__uws_send_text(double connection, char* text);
GMEXPORT double __EXT_NATIVE__uws_ping(double connection);
GMEXPORT double __EXT_NATIVE__uws_close(double connection, double code, char* reason);
GMEXPORT double __EXT_NATIVE__uws_terminate(double connection);
GMEXPORT double __EXT_NATIVE__uws_get_state(double connection, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__uws_get_kind(double connection, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__uws_get_server(double connection);
GMEXPORT char* __EXT_NATIVE__uws_get_address(double connection);
GMEXPORT double __EXT_NATIVE__uws_get_buffered_amount(double connection);
GMEXPORT double __EXT_NATIVE__uws_message_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__uws_message_free(double message);
GMEXPORT double __EXT_NATIVE__uws_http_respond(double request, double status, char* headers, char* body);
GMEXPORT double __EXT_NATIVE__uws_http_respond_buffer(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__uws_http_read_body(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT char* __EXT_NATIVE__uws_http_get_header(double request, char* name);

