// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMuWebSocketsInternal : NSObject
- (char*)__EXT_NATIVE__uws_get_version;
- (char*)__EXT_NATIVE__uws_last_error;
- (double)__EXT_NATIVE__uws_shutdown;
- (double)__EXT_NATIVE__uws_get_stats:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__uws_server_listen:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__uws_http_listen:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__uws_server_on_request:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__uws_server_close:(double)server;
- (double)__EXT_NATIVE__uws_server_get_port:(double)server;
- (double)__EXT_NATIVE__uws_server_get_connection_count:(double)server;
- (double)__EXT_NATIVE__uws_server_broadcast:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__uws_server_broadcast_text:(double)server arg1:(char*)text;
- (double)__EXT_NATIVE__uws_subscribe:(double)connection arg1:(char*)topic;
- (double)__EXT_NATIVE__uws_unsubscribe:(double)connection arg1:(char*)topic;
- (double)__EXT_NATIVE__uws_is_subscribed:(double)connection arg1:(char*)topic;
- (double)__EXT_NATIVE__uws_server_publish:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__uws_server_publish_text:(double)server arg1:(char*)topic arg2:(char*)text;
- (double)__EXT_NATIVE__uws_server_get_subscriber_count:(double)server arg1:(char*)topic;
- (double)__EXT_NATIVE__uws_client_connect:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__uws_send:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__uws_send_text:(double)connection arg1:(char*)text;
- (double)__EXT_NATIVE__uws_ping:(double)connection;
- (double)__EXT_NATIVE__uws_close:(double)connection arg1:(double)code arg2:(char*)reason;
- (double)__EXT_NATIVE__uws_terminate:(double)connection;
- (double)__EXT_NATIVE__uws_get_state:(double)connection arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__uws_get_kind:(double)connection arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__uws_get_server:(double)connection;
- (char*)__EXT_NATIVE__uws_get_address:(double)connection;
- (double)__EXT_NATIVE__uws_get_buffered_amount:(double)connection;
- (double)__EXT_NATIVE__uws_message_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__uws_message_free:(double)message;
- (double)__EXT_NATIVE__uws_http_respond:(double)request arg1:(double)status arg2:(char*)headers arg3:(char*)body;
- (double)__EXT_NATIVE__uws_http_respond_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__uws_http_read_body:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (char*)__EXT_NATIVE__uws_http_get_header:(double)request arg1:(char*)name;
- (double)__EXT_NATIVE__GMuWebSockets_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMuWebSockets_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

