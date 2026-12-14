package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMuWebSocketsBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMuWebSockets");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMuWebSockets_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMuWebSockets_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__uws_get_version();
    public static native String __EXT_JNI__uws_last_error();
    public static native double __EXT_JNI__uws_shutdown();
    public static native double __EXT_JNI__uws_get_stats(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__uws_server_listen(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__uws_http_listen(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__uws_server_on_request(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__uws_server_close(double server);
    public static native double __EXT_JNI__uws_server_get_port(double server);
    public static native double __EXT_JNI__uws_server_get_connection_count(double server);
    public static native double __EXT_JNI__uws_server_broadcast(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__uws_server_broadcast_text(double server, String text);
    public static native double __EXT_JNI__uws_subscribe(double connection, String topic);
    public static native double __EXT_JNI__uws_unsubscribe(double connection, String topic);
    public static native double __EXT_JNI__uws_is_subscribed(double connection, String topic);
    public static native double __EXT_JNI__uws_server_publish(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__uws_server_publish_text(double server, String topic, String text);
    public static native double __EXT_JNI__uws_server_get_subscriber_count(double server, String topic);
    public static native double __EXT_JNI__uws_client_connect(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__uws_send(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__uws_send_text(double connection, String text);
    public static native double __EXT_JNI__uws_ping(double connection);
    public static native double __EXT_JNI__uws_close(double connection, double code, String reason);
    public static native double __EXT_JNI__uws_terminate(double connection);
    public static native double __EXT_JNI__uws_get_state(double connection, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__uws_get_kind(double connection, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__uws_get_server(double connection);
    public static native String __EXT_JNI__uws_get_address(double connection);
    public static native double __EXT_JNI__uws_get_buffered_amount(double connection);
    public static native double __EXT_JNI__uws_message_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__uws_message_free(double message);
    public static native double __EXT_JNI__uws_http_respond(double request, double status, String headers, String body);
    public static native double __EXT_JNI__uws_http_respond_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__uws_http_read_body(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__uws_http_get_header(double request, String name);
}