// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class UwsError : std::int32_t
    {
        Ok = 0,
        InvalidArgument = -1,
        InvalidHandle = -2,
        ListenFailed = -3,
        NotConnected = -4,
        Unsupported = -5,
        TooLarge = -6,
        ShutDown = -7,
        Timeout = -8
    };

    enum class UwsConnectionKind : std::int32_t
    {
        None = 0,
        Server = 1,
        Client = 2
    };

    enum class UwsConnectionState : std::int32_t
    {
        Closed = 0,
        Connecting = 1,
        Open = 2,
        Closing = 3
    };

    enum class UwsCloseCode : std::int32_t
    {
        Normal = 1000,
        GoingAway = 1001,
        ProtocolError = 1002,
        UnsupportedData = 1003,
        NoStatus = 1005,
        Abnormal = 1006,
        InvalidPayload = 1007,
        PolicyViolation = 1008,
        MessageTooBig = 1009,
        InternalError = 1011
    };

}


namespace gm_structs
{
    struct UwsServerSettings;
    struct UwsClientSettings;
    struct UwsOpenEvent;
    struct UwsMessageEvent;
    struct UwsCloseEvent;
    struct UwsHttpRequest;
    struct UwsStats;

    struct UwsServerSettings
    {
        std::optional<std::int32_t> port;
        std::optional<std::string> host;
        std::optional<std::string> path;
        std::optional<std::int32_t> max_payload;
        std::optional<std::int32_t> idle_timeout;
        std::optional<std::int32_t> max_backpressure;
        std::optional<bool> close_on_backpressure_limit;
        std::optional<bool> send_pings;
        std::optional<std::int32_t> max_body;
        std::optional<std::int32_t> request_timeout;
    };

    struct UwsClientSettings
    {
        std::optional<std::int32_t> max_payload;
        std::optional<std::int32_t> connect_timeout;
        std::optional<std::string> protocol;
        std::optional<std::string> headers;
    };

    struct UwsOpenEvent
    {
        std::int32_t connection;
        std::int32_t server;
        std::string address;
        std::string url;
        std::string query;
        std::string protocol;
        std::string headers;
    };

    struct UwsMessageEvent
    {
        std::int32_t connection;
        std::int32_t server;
        bool binary;
        std::int32_t size;
        std::string text;
        std::int32_t message;
    };

    struct UwsCloseEvent
    {
        std::int32_t connection;
        std::int32_t server;
        std::int32_t code;
        std::string reason;
        bool was_open;
    };

    struct UwsHttpRequest
    {
        std::int32_t request;
        std::int32_t server;
        std::string method;
        std::string url;
        std::string query;
        std::string headers;
        std::string body;
        std::int32_t body_size;
        std::string address;
    };

    struct UwsStats
    {
        std::int32_t servers;
        std::int32_t server_connections;
        std::int32_t client_connections;
        double messages_in;
        double messages_out;
        double bytes_in;
        double bytes_out;
        double http_requests;
        std::int32_t pending_messages;
        std::int32_t pending_requests;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::UwsServerSettings>(gm::byteio::IByteWriter& _buf, const gm_structs::UwsServerSettings& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.port);
        gm::wire::codec::writeValue(_buf, obj.host);
        gm::wire::codec::writeValue(_buf, obj.path);
        gm::wire::codec::writeValue(_buf, obj.max_payload);
        gm::wire::codec::writeValue(_buf, obj.idle_timeout);
        gm::wire::codec::writeValue(_buf, obj.max_backpressure);
        gm::wire::codec::writeValue(_buf, obj.close_on_backpressure_limit);
        gm::wire::codec::writeValue(_buf, obj.send_pings);
        gm::wire::codec::writeValue(_buf, obj.max_body);
        gm::wire::codec::writeValue(_buf, obj.request_timeout);
    }

    template<>
    inline gm_structs::UwsServerSettings readValue<gm_structs::UwsServerSettings>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::UwsServerSettings obj;
        obj.port = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.host = gm::wire::codec::readOptional<std::string>(_buf);
        obj.path = gm::wire::codec::readOptional<std::string>(_buf);
        obj.max_payload = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.idle_timeout = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.max_backpressure = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.close_on_backpressure_limit = gm::wire::codec::readOptional<bool>(_buf);
        obj.send_pings = gm::wire::codec::readOptional<bool>(_buf);
        obj.max_body = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.request_timeout = gm::wire::codec::readOptional<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::UwsClientSettings>(gm::byteio::IByteWriter& _buf, const gm_structs::UwsClientSettings& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.max_payload);
        gm::wire::codec::writeValue(_buf, obj.connect_timeout);
        gm::wire::codec::writeValue(_buf, obj.protocol);
        gm::wire::codec::writeValue(_buf, obj.headers);
    }

    template<>
    inline gm_structs::UwsClientSettings readValue<gm_structs::UwsClientSettings>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::UwsClientSettings obj;
        obj.max_payload = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.connect_timeout = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.protocol = gm::wire::codec::readOptional<std::string>(_buf);
        obj.headers = gm::wire::codec::readOptional<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::UwsOpenEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::UwsOpenEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.connection);
        gm::wire::codec::writeValue(_buf, obj.server);
        gm::wire::codec::writeValue(_buf, obj.address);
        gm::wire::codec::writeValue(_buf, obj.url);
        gm::wire::codec::writeValue(_buf, obj.query);
        gm::wire::codec::writeValue(_buf, obj.protocol);
        gm::wire::codec::writeValue(_buf, obj.headers);
    }

    template<>
    inline gm_structs::UwsOpenEvent readValue<gm_structs::UwsOpenEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::UwsOpenEvent obj;
        obj.connection = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.server = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.address = gm::wire::codec::readValue<std::string>(_buf);
        obj.url = gm::wire::codec::readValue<std::string>(_buf);
        obj.query = gm::wire::codec::readValue<std::string>(_buf);
        obj.protocol = gm::wire::codec::readValue<std::string>(_buf);
        obj.headers = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::UwsMessageEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::UwsMessageEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.connection);
        gm::wire::codec::writeValue(_buf, obj.server);
        gm::wire::codec::writeValue(_buf, obj.binary);
        gm::wire::codec::writeValue(_buf, obj.size);
        gm::wire::codec::writeValue(_buf, obj.text);
        gm::wire::codec::writeValue(_buf, obj.message);
    }

    template<>
    inline gm_structs::UwsMessageEvent readValue<gm_structs::UwsMessageEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::UwsMessageEvent obj;
        obj.connection = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.server = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.binary = gm::wire::codec::readValue<bool>(_buf);
        obj.size = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.text = gm::wire::codec::readValue<std::string>(_buf);
        obj.message = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::UwsCloseEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::UwsCloseEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.connection);
        gm::wire::codec::writeValue(_buf, obj.server);
        gm::wire::codec::writeValue(_buf, obj.code);
        gm::wire::codec::writeValue(_buf, obj.reason);
        gm::wire::codec::writeValue(_buf, obj.was_open);
    }

    template<>
    inline gm_structs::UwsCloseEvent readValue<gm_structs::UwsCloseEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::UwsCloseEvent obj;
        obj.connection = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.server = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.code = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.reason = gm::wire::codec::readValue<std::string>(_buf);
        obj.was_open = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::UwsHttpRequest>(gm::byteio::IByteWriter& _buf, const gm_structs::UwsHttpRequest& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.request);
        gm::wire::codec::writeValue(_buf, obj.server);
        gm::wire::codec::writeValue(_buf, obj.method);
        gm::wire::codec::writeValue(_buf, obj.url);
        gm::wire::codec::writeValue(_buf, obj.query);
        gm::wire::codec::writeValue(_buf, obj.headers);
        gm::wire::codec::writeValue(_buf, obj.body);
        gm::wire::codec::writeValue(_buf, obj.body_size);
        gm::wire::codec::writeValue(_buf, obj.address);
    }

    template<>
    inline gm_structs::UwsHttpRequest readValue<gm_structs::UwsHttpRequest>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::UwsHttpRequest obj;
        obj.request = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.server = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.method = gm::wire::codec::readValue<std::string>(_buf);
        obj.url = gm::wire::codec::readValue<std::string>(_buf);
        obj.query = gm::wire::codec::readValue<std::string>(_buf);
        obj.headers = gm::wire::codec::readValue<std::string>(_buf);
        obj.body = gm::wire::codec::readValue<std::string>(_buf);
        obj.body_size = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.address = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::UwsStats>(gm::byteio::IByteWriter& _buf, const gm_structs::UwsStats& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.servers);
        gm::wire::codec::writeValue(_buf, obj.server_connections);
        gm::wire::codec::writeValue(_buf, obj.client_connections);
        gm::wire::codec::writeValue(_buf, obj.messages_in);
        gm::wire::codec::writeValue(_buf, obj.messages_out);
        gm::wire::codec::writeValue(_buf, obj.bytes_in);
        gm::wire::codec::writeValue(_buf, obj.bytes_out);
        gm::wire::codec::writeValue(_buf, obj.http_requests);
        gm::wire::codec::writeValue(_buf, obj.pending_messages);
        gm::wire::codec::writeValue(_buf, obj.pending_requests);
    }

    template<>
    inline gm_structs::UwsStats readValue<gm_structs::UwsStats>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::UwsStats obj;
        obj.servers = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.server_connections = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.client_connections = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.messages_in = gm::wire::codec::readValue<double>(_buf);
        obj.messages_out = gm::wire::codec::readValue<double>(_buf);
        obj.bytes_in = gm::wire::codec::readValue<double>(_buf);
        obj.bytes_out = gm::wire::codec::readValue<double>(_buf);
        obj.http_requests = gm::wire::codec::readValue<double>(_buf);
        obj.pending_messages = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.pending_requests = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::UwsServerSettings>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::UwsClientSettings>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::UwsOpenEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::UwsMessageEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::UwsCloseEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::UwsHttpRequest>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

    template<>
    struct gm_struct_traits<gm_structs::UwsStats>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 6;
    };

}

std::string uws_get_version();
std::string uws_last_error();
void uws_shutdown();
gm_structs::UwsStats uws_get_stats();
std::int32_t uws_server_listen(const std::optional<gm_structs::UwsServerSettings>& settings, const gm::wire::GMFunction& on_open, const gm::wire::GMFunction& on_message, const gm::wire::GMFunction& on_close);
std::int32_t uws_http_listen(const std::optional<gm_structs::UwsServerSettings>& settings, const gm::wire::GMFunction& on_request);
std::int32_t uws_server_on_request(std::int32_t server, const gm::wire::GMFunction& on_request);
std::int32_t uws_server_close(std::int32_t server);
std::int32_t uws_server_get_port(std::int32_t server);
std::int32_t uws_server_get_connection_count(std::int32_t server);
std::int32_t uws_server_broadcast(std::int32_t server, gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size, bool binary);
std::int32_t uws_server_broadcast_text(std::int32_t server, std::string_view text);
std::int32_t uws_subscribe(std::int32_t connection, std::string_view topic);
std::int32_t uws_unsubscribe(std::int32_t connection, std::string_view topic);
bool uws_is_subscribed(std::int32_t connection, std::string_view topic);
std::int32_t uws_server_publish(std::int32_t server, std::string_view topic, gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size, bool binary);
std::int32_t uws_server_publish_text(std::int32_t server, std::string_view topic, std::string_view text);
std::int32_t uws_server_get_subscriber_count(std::int32_t server, std::string_view topic);
std::int32_t uws_client_connect(std::string_view url, const std::optional<gm_structs::UwsClientSettings>& settings, const gm::wire::GMFunction& on_open, const gm::wire::GMFunction& on_message, const gm::wire::GMFunction& on_close);
std::int32_t uws_send(std::int32_t connection, gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size, bool binary);
std::int32_t uws_send_text(std::int32_t connection, std::string_view text);
std::int32_t uws_ping(std::int32_t connection);
std::int32_t uws_close(std::int32_t connection, std::int32_t code, std::string_view reason);
std::int32_t uws_terminate(std::int32_t connection);
gm_enums::UwsConnectionState uws_get_state(std::int32_t connection);
gm_enums::UwsConnectionKind uws_get_kind(std::int32_t connection);
std::int32_t uws_get_server(std::int32_t connection);
std::string uws_get_address(std::int32_t connection);
std::int32_t uws_get_buffered_amount(std::int32_t connection);
std::int32_t uws_message_read(std::int32_t message, gm::wire::GMBuffer dest, std::int32_t offset);
std::int32_t uws_message_free(std::int32_t message);
std::int32_t uws_http_respond(std::int32_t request, std::int32_t status, std::string_view headers, std::string_view body);
std::int32_t uws_http_respond_buffer(std::int32_t request, std::int32_t status, std::string_view headers, gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size);
std::int32_t uws_http_read_body(std::int32_t request, gm::wire::GMBuffer dest, std::int32_t offset);
std::string uws_http_get_header(std::int32_t request, std::string_view name);
