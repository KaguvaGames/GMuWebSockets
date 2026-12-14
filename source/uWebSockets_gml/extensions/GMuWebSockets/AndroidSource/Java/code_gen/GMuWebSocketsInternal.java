package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMuWebSocketsBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMuWebSocketsInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMuWebSockets_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMuWebSockets_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMuWebSockets_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMuWebSockets_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__uws_get_version()
    {
        return __EXT_JNI__uws_get_version();
    }
    public String __EXT_NATIVE__uws_last_error()
    {
        return __EXT_JNI__uws_last_error();
    }
    public double __EXT_NATIVE__uws_shutdown()
    {
        return __EXT_JNI__uws_shutdown();
    }
    public double __EXT_NATIVE__uws_get_stats(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__uws_get_stats(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__uws_server_listen(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__uws_server_listen(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__uws_http_listen(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__uws_http_listen(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__uws_server_on_request(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__uws_server_on_request(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__uws_server_close(double server)
    {
        return __EXT_JNI__uws_server_close(server);
    }
    public double __EXT_NATIVE__uws_server_get_port(double server)
    {
        return __EXT_JNI__uws_server_get_port(server);
    }
    public double __EXT_NATIVE__uws_server_get_connection_count(double server)
    {
        return __EXT_JNI__uws_server_get_connection_count(server);
    }
    public double __EXT_NATIVE__uws_server_broadcast(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__uws_server_broadcast(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__uws_server_broadcast_text(double server, String text)
    {
        return __EXT_JNI__uws_server_broadcast_text(server, text);
    }
    public double __EXT_NATIVE__uws_subscribe(double connection, String topic)
    {
        return __EXT_JNI__uws_subscribe(connection, topic);
    }
    public double __EXT_NATIVE__uws_unsubscribe(double connection, String topic)
    {
        return __EXT_JNI__uws_unsubscribe(connection, topic);
    }
    public double __EXT_NATIVE__uws_is_subscribed(double connection, String topic)
    {
        return __EXT_JNI__uws_is_subscribed(connection, topic);
    }
    public double __EXT_NATIVE__uws_server_publish(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__uws_server_publish(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__uws_server_publish_text(double server, String topic, String text)
    {
        return __EXT_JNI__uws_server_publish_text(server, topic, text);
    }
    public double __EXT_NATIVE__uws_server_get_subscriber_count(double server, String topic)
    {
        return __EXT_JNI__uws_server_get_subscriber_count(server, topic);
    }
    public double __EXT_NATIVE__uws_client_connect(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__uws_client_connect(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__uws_send(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__uws_send(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__uws_send_text(double connection, String text)
    {
        return __EXT_JNI__uws_send_text(connection, text);
    }
    public double __EXT_NATIVE__uws_ping(double connection)
    {
        return __EXT_JNI__uws_ping(connection);
    }
    public double __EXT_NATIVE__uws_close(double connection, double code, String reason)
    {
        return __EXT_JNI__uws_close(connection, code, reason);
    }
    public double __EXT_NATIVE__uws_terminate(double connection)
    {
        return __EXT_JNI__uws_terminate(connection);
    }
    public double __EXT_NATIVE__uws_get_state(double connection, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__uws_get_state(connection, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__uws_get_kind(double connection, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__uws_get_kind(connection, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__uws_get_server(double connection)
    {
        return __EXT_JNI__uws_get_server(connection);
    }
    public String __EXT_NATIVE__uws_get_address(double connection)
    {
        return __EXT_JNI__uws_get_address(connection);
    }
    public double __EXT_NATIVE__uws_get_buffered_amount(double connection)
    {
        return __EXT_JNI__uws_get_buffered_amount(connection);
    }
    public double __EXT_NATIVE__uws_message_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__uws_message_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__uws_message_free(double message)
    {
        return __EXT_JNI__uws_message_free(message);
    }
    public double __EXT_NATIVE__uws_http_respond(double request, double status, String headers, String body)
    {
        return __EXT_JNI__uws_http_respond(request, status, headers, body);
    }
    public double __EXT_NATIVE__uws_http_respond_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__uws_http_respond_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__uws_http_read_body(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__uws_http_read_body(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__uws_http_get_header(double request, String name)
    {
        return __EXT_JNI__uws_http_get_header(request, name);
    }
}