// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMuWebSocketsInternal_native.h"
#include "GMuWebSocketsInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMuWebSockets_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMuWebSockets_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__uws_get_version()
{
    static std::string __result;
    __result = uws_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__uws_last_error()
{
    static std::string __result;
    __result = uws_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__uws_shutdown()
{
    uws_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__uws_get_stats(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = uws_get_stats();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct UwsStats
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__uws_server_listen(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: settings, type: optional<struct UwsServerSettings>
    std::optional<gm_structs::UwsServerSettings> settings = gm::wire::codec::readOptional<gm_structs::UwsServerSettings>(__br);

    // field: on_open, type: Function
    gm::wire::GMFunction on_open = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    // field: on_message, type: Function
    gm::wire::GMFunction on_message = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    // field: on_close, type: Function
    gm::wire::GMFunction on_close = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = uws_server_listen(settings, on_open, on_message, on_close);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_http_listen(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: settings, type: optional<struct UwsServerSettings>
    std::optional<gm_structs::UwsServerSettings> settings = gm::wire::codec::readOptional<gm_structs::UwsServerSettings>(__br);

    // field: on_request, type: Function
    gm::wire::GMFunction on_request = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = uws_http_listen(settings, on_request);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_server_on_request(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: server, type: Int32
    std::int32_t server = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: on_request, type: Function
    gm::wire::GMFunction on_request = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = uws_server_on_request(server, on_request);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_server_close(double server)
{
    auto&& __result = uws_server_close(static_cast<std::int32_t>(server));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_server_get_port(double server)
{
    auto&& __result = uws_server_get_port(static_cast<std::int32_t>(server));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_server_get_connection_count(double server)
{
    auto&& __result = uws_server_get_connection_count(static_cast<std::int32_t>(server));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_server_broadcast(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: server, type: Int32
    std::int32_t server = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: binary, type: Bool
    bool binary = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = uws_server_broadcast(server, data, offset, size, binary);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_server_broadcast_text(double server, char* text)
{
    auto&& __result = uws_server_broadcast_text(static_cast<std::int32_t>(server), text);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_subscribe(double connection, char* topic)
{
    auto&& __result = uws_subscribe(static_cast<std::int32_t>(connection), topic);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_unsubscribe(double connection, char* topic)
{
    auto&& __result = uws_unsubscribe(static_cast<std::int32_t>(connection), topic);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_is_subscribed(double connection, char* topic)
{
    auto&& __result = uws_is_subscribed(static_cast<std::int32_t>(connection), topic);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_server_publish(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: server, type: Int32
    std::int32_t server = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: topic, type: String
    std::string_view topic = gm::wire::codec::readValue<std::string_view>(__br);

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: binary, type: Bool
    bool binary = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = uws_server_publish(server, topic, data, offset, size, binary);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_server_publish_text(double server, char* topic, char* text)
{
    auto&& __result = uws_server_publish_text(static_cast<std::int32_t>(server), topic, text);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_server_get_subscriber_count(double server, char* topic)
{
    auto&& __result = uws_server_get_subscriber_count(static_cast<std::int32_t>(server), topic);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_client_connect(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: url, type: String
    std::string_view url = gm::wire::codec::readValue<std::string_view>(__br);

    // field: settings, type: optional<struct UwsClientSettings>
    std::optional<gm_structs::UwsClientSettings> settings = gm::wire::codec::readOptional<gm_structs::UwsClientSettings>(__br);

    // field: on_open, type: Function
    gm::wire::GMFunction on_open = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    // field: on_message, type: Function
    gm::wire::GMFunction on_message = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    // field: on_close, type: Function
    gm::wire::GMFunction on_close = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = uws_client_connect(url, settings, on_open, on_message, on_close);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_send(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: connection, type: Int32
    std::int32_t connection = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: binary, type: Bool
    bool binary = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = uws_send(connection, data, offset, size, binary);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_send_text(double connection, char* text)
{
    auto&& __result = uws_send_text(static_cast<std::int32_t>(connection), text);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_ping(double connection)
{
    auto&& __result = uws_ping(static_cast<std::int32_t>(connection));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_close(double connection, double code, char* reason)
{
    auto&& __result = uws_close(static_cast<std::int32_t>(connection), static_cast<std::int32_t>(code), reason);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_terminate(double connection)
{
    auto&& __result = uws_terminate(static_cast<std::int32_t>(connection));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_get_state(double connection, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = uws_get_state(static_cast<std::int32_t>(connection));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum UwsConnectionState
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__uws_get_kind(double connection, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = uws_get_kind(static_cast<std::int32_t>(connection));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum UwsConnectionKind
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__uws_get_server(double connection)
{
    auto&& __result = uws_get_server(static_cast<std::int32_t>(connection));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__uws_get_address(double connection)
{
    static std::string __result;
    __result = uws_get_address(static_cast<std::int32_t>(connection));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__uws_get_buffered_amount(double connection)
{
    auto&& __result = uws_get_buffered_amount(static_cast<std::int32_t>(connection));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_message_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: message, type: Int32
    std::int32_t message = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: dest, type: Buffer
    gm::wire::GMBuffer dest = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = uws_message_read(message, dest, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_message_free(double message)
{
    auto&& __result = uws_message_free(static_cast<std::int32_t>(message));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_http_respond(double request, double status, char* headers, char* body)
{
    auto&& __result = uws_http_respond(static_cast<std::int32_t>(request), static_cast<std::int32_t>(status), headers, body);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_http_respond_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: request, type: Int32
    std::int32_t request = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: status, type: Int32
    std::int32_t status = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: headers, type: String
    std::string_view headers = gm::wire::codec::readValue<std::string_view>(__br);

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = uws_http_respond_buffer(request, status, headers, data, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__uws_http_read_body(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: request, type: Int32
    std::int32_t request = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: dest, type: Buffer
    gm::wire::GMBuffer dest = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = uws_http_read_body(request, dest, offset);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__uws_http_get_header(double request, char* name)
{
    static std::string __result;
    __result = uws_http_get_header(static_cast<std::int32_t>(request), name);
    return (char*)__result.c_str();
}

