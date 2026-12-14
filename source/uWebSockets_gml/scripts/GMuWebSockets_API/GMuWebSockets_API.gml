// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum UwsError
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
}

enum UwsConnectionKind
{
    None = 0,
    Server = 1,
    Client = 2
}

enum UwsConnectionState
{
    Closed = 0,
    Connecting = 1,
    Open = 2,
    Closing = 3
}

enum UwsCloseCode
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
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.UwsServerSettings}
 */
function UwsServerSettings() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1779174584;

    self.port = undefined;
    self.host = undefined;
    self.path = undefined;
    self.max_payload = undefined;
    self.idle_timeout = undefined;
    self.max_backpressure = undefined;
    self.close_on_backpressure_limit = undefined;
    self.send_pings = undefined;
    self.max_body = undefined;
    self.request_timeout = undefined;

}

/**
 * @returns {Struct.UwsClientSettings}
 */
function UwsClientSettings() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3876929084;

    self.max_payload = undefined;
    self.connect_timeout = undefined;
    self.protocol = undefined;
    self.headers = undefined;

}

/**
 * @returns {Struct.UwsOpenEvent}
 */
function UwsOpenEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1591006790;

    self.connection = undefined;
    self.server = undefined;
    self.address = undefined;
    self.url = undefined;
    self.query = undefined;
    self.protocol = undefined;
    self.headers = undefined;

}

/**
 * @returns {Struct.UwsMessageEvent}
 */
function UwsMessageEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2538084931;

    self.connection = undefined;
    self.server = undefined;
    self.binary = undefined;
    self.size = undefined;
    self.text = undefined;
    self.message = undefined;

}

/**
 * @returns {Struct.UwsCloseEvent}
 */
function UwsCloseEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1956827754;

    self.connection = undefined;
    self.server = undefined;
    self.code = undefined;
    self.reason = undefined;
    self.was_open = undefined;

}

/**
 * @returns {Struct.UwsHttpRequest}
 */
function UwsHttpRequest() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 7912327;

    self.request = undefined;
    self.server = undefined;
    self.method = undefined;
    self.url = undefined;
    self.query = undefined;
    self.headers = undefined;
    self.body = undefined;
    self.body_size = undefined;
    self.address = undefined;

}

/**
 * @returns {Struct.UwsStats}
 */
function UwsStats() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 298296785;

    self.servers = undefined;
    self.server_connections = undefined;
    self.client_connections = undefined;
    self.messages_in = undefined;
    self.messages_out = undefined;
    self.bytes_in = undefined;
    self.bytes_out = undefined;
    self.http_requests = undefined;
    self.pending_messages = undefined;
    self.pending_requests = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __UwsServerSettings_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.UwsServerSettings} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __UwsServerSettings_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: port, type: optional<Int32>
        if (is_undefined(self.port))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.port)) show_error($"{_where} :: self.port expected number", true);
            buffer_write(_buffer, buffer_s32, self.port);
        }

        // field: host, type: optional<String>
        if (is_undefined(self.host))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.host)) show_error($"{_where} :: self.host expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.host));
            buffer_write(_buffer, buffer_string, self.host);
        }

        // field: path, type: optional<String>
        if (is_undefined(self.path))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.path)) show_error($"{_where} :: self.path expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.path));
            buffer_write(_buffer, buffer_string, self.path);
        }

        // field: max_payload, type: optional<Int32>
        if (is_undefined(self.max_payload))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_payload)) show_error($"{_where} :: self.max_payload expected number", true);
            buffer_write(_buffer, buffer_s32, self.max_payload);
        }

        // field: idle_timeout, type: optional<Int32>
        if (is_undefined(self.idle_timeout))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.idle_timeout)) show_error($"{_where} :: self.idle_timeout expected number", true);
            buffer_write(_buffer, buffer_s32, self.idle_timeout);
        }

        // field: max_backpressure, type: optional<Int32>
        if (is_undefined(self.max_backpressure))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_backpressure)) show_error($"{_where} :: self.max_backpressure expected number", true);
            buffer_write(_buffer, buffer_s32, self.max_backpressure);
        }

        // field: close_on_backpressure_limit, type: optional<Bool>
        if (is_undefined(self.close_on_backpressure_limit))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.close_on_backpressure_limit)) show_error($"{_where} :: self.close_on_backpressure_limit expected bool", true);
            buffer_write(_buffer, buffer_bool, self.close_on_backpressure_limit);
        }

        // field: send_pings, type: optional<Bool>
        if (is_undefined(self.send_pings))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.send_pings)) show_error($"{_where} :: self.send_pings expected bool", true);
            buffer_write(_buffer, buffer_bool, self.send_pings);
        }

        // field: max_body, type: optional<Int32>
        if (is_undefined(self.max_body))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_body)) show_error($"{_where} :: self.max_body expected number", true);
            buffer_write(_buffer, buffer_s32, self.max_body);
        }

        // field: request_timeout, type: optional<Int32>
        if (is_undefined(self.request_timeout))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.request_timeout)) show_error($"{_where} :: self.request_timeout expected number", true);
            buffer_write(_buffer, buffer_s32, self.request_timeout);
        }

    }
}

/**
 * @func __UwsServerSettings_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.UwsServerSettings}
 * @ignore
 */
function __UwsServerSettings_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new UwsServerSettings();
    with (_inst)
    {
        // field: port, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.port = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.port = undefined;
        }

        // field: host, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.host = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.host = undefined;
        }

        // field: path, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.path = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.path = undefined;
        }

        // field: max_payload, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_payload = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.max_payload = undefined;
        }

        // field: idle_timeout, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.idle_timeout = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.idle_timeout = undefined;
        }

        // field: max_backpressure, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_backpressure = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.max_backpressure = undefined;
        }

        // field: close_on_backpressure_limit, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.close_on_backpressure_limit = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.close_on_backpressure_limit = undefined;
        }

        // field: send_pings, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.send_pings = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.send_pings = undefined;
        }

        // field: max_body, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_body = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.max_body = undefined;
        }

        // field: request_timeout, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.request_timeout = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.request_timeout = undefined;
        }

    }

    return _inst;
}

/**
 * @func __UwsClientSettings_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.UwsClientSettings} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __UwsClientSettings_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: max_payload, type: optional<Int32>
        if (is_undefined(self.max_payload))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_payload)) show_error($"{_where} :: self.max_payload expected number", true);
            buffer_write(_buffer, buffer_s32, self.max_payload);
        }

        // field: connect_timeout, type: optional<Int32>
        if (is_undefined(self.connect_timeout))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.connect_timeout)) show_error($"{_where} :: self.connect_timeout expected number", true);
            buffer_write(_buffer, buffer_s32, self.connect_timeout);
        }

        // field: protocol, type: optional<String>
        if (is_undefined(self.protocol))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.protocol)) show_error($"{_where} :: self.protocol expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.protocol));
            buffer_write(_buffer, buffer_string, self.protocol);
        }

        // field: headers, type: optional<String>
        if (is_undefined(self.headers))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.headers)) show_error($"{_where} :: self.headers expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.headers));
            buffer_write(_buffer, buffer_string, self.headers);
        }

    }
}

/**
 * @func __UwsClientSettings_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.UwsClientSettings}
 * @ignore
 */
function __UwsClientSettings_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new UwsClientSettings();
    with (_inst)
    {
        // field: max_payload, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_payload = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.max_payload = undefined;
        }

        // field: connect_timeout, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.connect_timeout = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.connect_timeout = undefined;
        }

        // field: protocol, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.protocol = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.protocol = undefined;
        }

        // field: headers, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.headers = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.headers = undefined;
        }

    }

    return _inst;
}

/**
 * @func __UwsOpenEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.UwsOpenEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __UwsOpenEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: connection, type: Int32
        if (!is_numeric(self.connection)) show_error($"{_where} :: self.connection expected number", true);
        buffer_write(_buffer, buffer_s32, self.connection);

        // field: server, type: Int32
        if (!is_numeric(self.server)) show_error($"{_where} :: self.server expected number", true);
        buffer_write(_buffer, buffer_s32, self.server);

        // field: address, type: String
        if (!is_string(self.address)) show_error($"{_where} :: self.address expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.address));
        buffer_write(_buffer, buffer_string, self.address);

        // field: url, type: String
        if (!is_string(self.url)) show_error($"{_where} :: self.url expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.url));
        buffer_write(_buffer, buffer_string, self.url);

        // field: query, type: String
        if (!is_string(self.query)) show_error($"{_where} :: self.query expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.query));
        buffer_write(_buffer, buffer_string, self.query);

        // field: protocol, type: String
        if (!is_string(self.protocol)) show_error($"{_where} :: self.protocol expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.protocol));
        buffer_write(_buffer, buffer_string, self.protocol);

        // field: headers, type: String
        if (!is_string(self.headers)) show_error($"{_where} :: self.headers expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.headers));
        buffer_write(_buffer, buffer_string, self.headers);

    }
}

/**
 * @func __UwsOpenEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.UwsOpenEvent}
 * @ignore
 */
function __UwsOpenEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new UwsOpenEvent();
    with (_inst)
    {
        // field: connection, type: Int32
        self.connection = buffer_read(_buffer, buffer_s32);

        // field: server, type: Int32
        self.server = buffer_read(_buffer, buffer_s32);

        // field: address, type: String
        buffer_read(_buffer, buffer_u32);
        self.address = buffer_read(_buffer, buffer_string);

        // field: url, type: String
        buffer_read(_buffer, buffer_u32);
        self.url = buffer_read(_buffer, buffer_string);

        // field: query, type: String
        buffer_read(_buffer, buffer_u32);
        self.query = buffer_read(_buffer, buffer_string);

        // field: protocol, type: String
        buffer_read(_buffer, buffer_u32);
        self.protocol = buffer_read(_buffer, buffer_string);

        // field: headers, type: String
        buffer_read(_buffer, buffer_u32);
        self.headers = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __UwsMessageEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.UwsMessageEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __UwsMessageEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: connection, type: Int32
        if (!is_numeric(self.connection)) show_error($"{_where} :: self.connection expected number", true);
        buffer_write(_buffer, buffer_s32, self.connection);

        // field: server, type: Int32
        if (!is_numeric(self.server)) show_error($"{_where} :: self.server expected number", true);
        buffer_write(_buffer, buffer_s32, self.server);

        // field: binary, type: Bool
        if (!is_bool(self.binary)) show_error($"{_where} :: self.binary expected bool", true);
        buffer_write(_buffer, buffer_bool, self.binary);

        // field: size, type: Int32
        if (!is_numeric(self.size)) show_error($"{_where} :: self.size expected number", true);
        buffer_write(_buffer, buffer_s32, self.size);

        // field: text, type: String
        if (!is_string(self.text)) show_error($"{_where} :: self.text expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.text));
        buffer_write(_buffer, buffer_string, self.text);

        // field: message, type: Int32
        if (!is_numeric(self.message)) show_error($"{_where} :: self.message expected number", true);
        buffer_write(_buffer, buffer_s32, self.message);

    }
}

/**
 * @func __UwsMessageEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.UwsMessageEvent}
 * @ignore
 */
function __UwsMessageEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new UwsMessageEvent();
    with (_inst)
    {
        // field: connection, type: Int32
        self.connection = buffer_read(_buffer, buffer_s32);

        // field: server, type: Int32
        self.server = buffer_read(_buffer, buffer_s32);

        // field: binary, type: Bool
        self.binary = bool(buffer_read(_buffer, buffer_bool));

        // field: size, type: Int32
        self.size = buffer_read(_buffer, buffer_s32);

        // field: text, type: String
        buffer_read(_buffer, buffer_u32);
        self.text = buffer_read(_buffer, buffer_string);

        // field: message, type: Int32
        self.message = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __UwsCloseEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.UwsCloseEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __UwsCloseEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: connection, type: Int32
        if (!is_numeric(self.connection)) show_error($"{_where} :: self.connection expected number", true);
        buffer_write(_buffer, buffer_s32, self.connection);

        // field: server, type: Int32
        if (!is_numeric(self.server)) show_error($"{_where} :: self.server expected number", true);
        buffer_write(_buffer, buffer_s32, self.server);

        // field: code, type: Int32
        if (!is_numeric(self.code)) show_error($"{_where} :: self.code expected number", true);
        buffer_write(_buffer, buffer_s32, self.code);

        // field: reason, type: String
        if (!is_string(self.reason)) show_error($"{_where} :: self.reason expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.reason));
        buffer_write(_buffer, buffer_string, self.reason);

        // field: was_open, type: Bool
        if (!is_bool(self.was_open)) show_error($"{_where} :: self.was_open expected bool", true);
        buffer_write(_buffer, buffer_bool, self.was_open);

    }
}

/**
 * @func __UwsCloseEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.UwsCloseEvent}
 * @ignore
 */
function __UwsCloseEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new UwsCloseEvent();
    with (_inst)
    {
        // field: connection, type: Int32
        self.connection = buffer_read(_buffer, buffer_s32);

        // field: server, type: Int32
        self.server = buffer_read(_buffer, buffer_s32);

        // field: code, type: Int32
        self.code = buffer_read(_buffer, buffer_s32);

        // field: reason, type: String
        buffer_read(_buffer, buffer_u32);
        self.reason = buffer_read(_buffer, buffer_string);

        // field: was_open, type: Bool
        self.was_open = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __UwsHttpRequest_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.UwsHttpRequest} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __UwsHttpRequest_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: request, type: Int32
        if (!is_numeric(self.request)) show_error($"{_where} :: self.request expected number", true);
        buffer_write(_buffer, buffer_s32, self.request);

        // field: server, type: Int32
        if (!is_numeric(self.server)) show_error($"{_where} :: self.server expected number", true);
        buffer_write(_buffer, buffer_s32, self.server);

        // field: method, type: String
        if (!is_string(self.method)) show_error($"{_where} :: self.method expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.method));
        buffer_write(_buffer, buffer_string, self.method);

        // field: url, type: String
        if (!is_string(self.url)) show_error($"{_where} :: self.url expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.url));
        buffer_write(_buffer, buffer_string, self.url);

        // field: query, type: String
        if (!is_string(self.query)) show_error($"{_where} :: self.query expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.query));
        buffer_write(_buffer, buffer_string, self.query);

        // field: headers, type: String
        if (!is_string(self.headers)) show_error($"{_where} :: self.headers expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.headers));
        buffer_write(_buffer, buffer_string, self.headers);

        // field: body, type: String
        if (!is_string(self.body)) show_error($"{_where} :: self.body expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.body));
        buffer_write(_buffer, buffer_string, self.body);

        // field: body_size, type: Int32
        if (!is_numeric(self.body_size)) show_error($"{_where} :: self.body_size expected number", true);
        buffer_write(_buffer, buffer_s32, self.body_size);

        // field: address, type: String
        if (!is_string(self.address)) show_error($"{_where} :: self.address expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.address));
        buffer_write(_buffer, buffer_string, self.address);

    }
}

/**
 * @func __UwsHttpRequest_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.UwsHttpRequest}
 * @ignore
 */
function __UwsHttpRequest_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new UwsHttpRequest();
    with (_inst)
    {
        // field: request, type: Int32
        self.request = buffer_read(_buffer, buffer_s32);

        // field: server, type: Int32
        self.server = buffer_read(_buffer, buffer_s32);

        // field: method, type: String
        buffer_read(_buffer, buffer_u32);
        self.method = buffer_read(_buffer, buffer_string);

        // field: url, type: String
        buffer_read(_buffer, buffer_u32);
        self.url = buffer_read(_buffer, buffer_string);

        // field: query, type: String
        buffer_read(_buffer, buffer_u32);
        self.query = buffer_read(_buffer, buffer_string);

        // field: headers, type: String
        buffer_read(_buffer, buffer_u32);
        self.headers = buffer_read(_buffer, buffer_string);

        // field: body, type: String
        buffer_read(_buffer, buffer_u32);
        self.body = buffer_read(_buffer, buffer_string);

        // field: body_size, type: Int32
        self.body_size = buffer_read(_buffer, buffer_s32);

        // field: address, type: String
        buffer_read(_buffer, buffer_u32);
        self.address = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __UwsStats_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.UwsStats} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __UwsStats_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: servers, type: Int32
        if (!is_numeric(self.servers)) show_error($"{_where} :: self.servers expected number", true);
        buffer_write(_buffer, buffer_s32, self.servers);

        // field: server_connections, type: Int32
        if (!is_numeric(self.server_connections)) show_error($"{_where} :: self.server_connections expected number", true);
        buffer_write(_buffer, buffer_s32, self.server_connections);

        // field: client_connections, type: Int32
        if (!is_numeric(self.client_connections)) show_error($"{_where} :: self.client_connections expected number", true);
        buffer_write(_buffer, buffer_s32, self.client_connections);

        // field: messages_in, type: Float64
        if (!is_numeric(self.messages_in)) show_error($"{_where} :: self.messages_in expected number", true);
        buffer_write(_buffer, buffer_f64, self.messages_in);

        // field: messages_out, type: Float64
        if (!is_numeric(self.messages_out)) show_error($"{_where} :: self.messages_out expected number", true);
        buffer_write(_buffer, buffer_f64, self.messages_out);

        // field: bytes_in, type: Float64
        if (!is_numeric(self.bytes_in)) show_error($"{_where} :: self.bytes_in expected number", true);
        buffer_write(_buffer, buffer_f64, self.bytes_in);

        // field: bytes_out, type: Float64
        if (!is_numeric(self.bytes_out)) show_error($"{_where} :: self.bytes_out expected number", true);
        buffer_write(_buffer, buffer_f64, self.bytes_out);

        // field: http_requests, type: Float64
        if (!is_numeric(self.http_requests)) show_error($"{_where} :: self.http_requests expected number", true);
        buffer_write(_buffer, buffer_f64, self.http_requests);

        // field: pending_messages, type: Int32
        if (!is_numeric(self.pending_messages)) show_error($"{_where} :: self.pending_messages expected number", true);
        buffer_write(_buffer, buffer_s32, self.pending_messages);

        // field: pending_requests, type: Int32
        if (!is_numeric(self.pending_requests)) show_error($"{_where} :: self.pending_requests expected number", true);
        buffer_write(_buffer, buffer_s32, self.pending_requests);

    }
}

/**
 * @func __UwsStats_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.UwsStats}
 * @ignore
 */
function __UwsStats_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new UwsStats();
    with (_inst)
    {
        // field: servers, type: Int32
        self.servers = buffer_read(_buffer, buffer_s32);

        // field: server_connections, type: Int32
        self.server_connections = buffer_read(_buffer, buffer_s32);

        // field: client_connections, type: Int32
        self.client_connections = buffer_read(_buffer, buffer_s32);

        // field: messages_in, type: Float64
        self.messages_in = buffer_read(_buffer, buffer_f64);

        // field: messages_out, type: Float64
        self.messages_out = buffer_read(_buffer, buffer_f64);

        // field: bytes_in, type: Float64
        self.bytes_in = buffer_read(_buffer, buffer_f64);

        // field: bytes_out, type: Float64
        self.bytes_out = buffer_read(_buffer, buffer_f64);

        // field: http_requests, type: Float64
        self.http_requests = buffer_read(_buffer, buffer_f64);

        // field: pending_messages, type: Int32
        self.pending_messages = buffer_read(_buffer, buffer_s32);

        // field: pending_requests, type: Int32
        self.pending_requests = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function uws_get_version (no wrapper is required)


// Skipping function uws_last_error (no wrapper is required)


// Skipping function uws_shutdown (no wrapper is required)


/**
 * @returns {Struct.UwsStats}
 */
function uws_get_stats()
{
    var __available__ = __GMuWebSockets_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __uws_get_stats(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __UwsStats_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Struct.UwsServerSettings} _settings
 * @param {Function} _on_open
 * @param {Function} _on_message
 * @param {Function} _on_close
 * @returns {Real}
 */
function uws_server_listen(_settings, _on_open, _on_message, _on_close)
{
    var __available__ = __GMuWebSockets_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMuWebSockets_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _settings, type: optional<struct UwsServerSettings>
    if (is_undefined(_settings))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_settings.__uid != 1779174584) show_error($"{_GMFUNCTION_} :: _settings expected UwsServerSettings", true);
        __UwsServerSettings_encode(_settings, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _on_open, type: Function
    if (!is_callable(_on_open)) show_error($"{_GMFUNCTION_} :: _on_open expected callable type", true);
    var _on_open_handle = __ext_core_function_register(_on_open, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _on_open_handle);

    // param: _on_message, type: Function
    if (!is_callable(_on_message)) show_error($"{_GMFUNCTION_} :: _on_message expected callable type", true);
    var _on_message_handle = __ext_core_function_register(_on_message, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _on_message_handle);

    // param: _on_close, type: Function
    if (!is_callable(_on_close)) show_error($"{_GMFUNCTION_} :: _on_close expected callable type", true);
    var _on_close_handle = __ext_core_function_register(_on_close, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _on_close_handle);

    var __return_value__ = __uws_server_listen(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Struct.UwsServerSettings} _settings
 * @param {Function} _on_request
 * @returns {Real}
 */
function uws_http_listen(_settings, _on_request)
{
    var __available__ = __GMuWebSockets_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMuWebSockets_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _settings, type: optional<struct UwsServerSettings>
    if (is_undefined(_settings))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_settings.__uid != 1779174584) show_error($"{_GMFUNCTION_} :: _settings expected UwsServerSettings", true);
        __UwsServerSettings_encode(_settings, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _on_request, type: Function
    if (!is_callable(_on_request)) show_error($"{_GMFUNCTION_} :: _on_request expected callable type", true);
    var _on_request_handle = __ext_core_function_register(_on_request, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _on_request_handle);

    var __return_value__ = __uws_http_listen(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _server
 * @param {Function} _on_request
 * @returns {Real}
 */
function uws_server_on_request(_server, _on_request)
{
    var __available__ = __GMuWebSockets_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMuWebSockets_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _server, type: Int32
    if (!is_numeric(_server)) show_error($"{_GMFUNCTION_} :: _server expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _server);

    // param: _on_request, type: Function
    if (!is_callable(_on_request)) show_error($"{_GMFUNCTION_} :: _on_request expected callable type", true);
    var _on_request_handle = __ext_core_function_register(_on_request, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _on_request_handle);

    var __return_value__ = __uws_server_on_request(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function uws_server_close (no wrapper is required)


// Skipping function uws_server_get_port (no wrapper is required)


// Skipping function uws_server_get_connection_count (no wrapper is required)


/**
 * @param {Real} _server
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Bool} _binary
 * @returns {Real}
 */
function uws_server_broadcast(_server, _data, _offset, _size, _binary)
{
    var __available__ = __GMuWebSockets_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _server, type: Int32
    if (!is_numeric(_server)) show_error($"{_GMFUNCTION_} :: _server expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _server);

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMuWebSockets_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _binary, type: Bool
    if (!is_bool(_binary)) show_error($"{_GMFUNCTION_} :: _binary expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _binary);

    var __return_value__ = __uws_server_broadcast(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function uws_server_broadcast_text (no wrapper is required)


// Skipping function uws_subscribe (no wrapper is required)


// Skipping function uws_unsubscribe (no wrapper is required)


// Skipping function uws_is_subscribed (no wrapper is required)


/**
 * @param {Real} _server
 * @param {String} _topic
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Bool} _binary
 * @returns {Real}
 */
function uws_server_publish(_server, _topic, _data, _offset, _size, _binary)
{
    var __available__ = __GMuWebSockets_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _server, type: Int32
    if (!is_numeric(_server)) show_error($"{_GMFUNCTION_} :: _server expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _server);

    // param: _topic, type: String
    if (!is_string(_topic)) show_error($"{_GMFUNCTION_} :: _topic expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_topic));
    buffer_write(__args_buffer__, buffer_string, _topic);

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMuWebSockets_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _binary, type: Bool
    if (!is_bool(_binary)) show_error($"{_GMFUNCTION_} :: _binary expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _binary);

    var __return_value__ = __uws_server_publish(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function uws_server_publish_text (no wrapper is required)


// Skipping function uws_server_get_subscriber_count (no wrapper is required)


/**
 * @param {String} _url
 * @param {Struct.UwsClientSettings} _settings
 * @param {Function} _on_open
 * @param {Function} _on_message
 * @param {Function} _on_close
 * @returns {Real}
 */
function uws_client_connect(_url, _settings, _on_open, _on_message, _on_close)
{
    var __available__ = __GMuWebSockets_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMuWebSockets_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _url, type: String
    if (!is_string(_url)) show_error($"{_GMFUNCTION_} :: _url expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_url));
    buffer_write(__args_buffer__, buffer_string, _url);

    // param: _settings, type: optional<struct UwsClientSettings>
    if (is_undefined(_settings))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_settings.__uid != 3876929084) show_error($"{_GMFUNCTION_} :: _settings expected UwsClientSettings", true);
        __UwsClientSettings_encode(_settings, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _on_open, type: Function
    if (!is_callable(_on_open)) show_error($"{_GMFUNCTION_} :: _on_open expected callable type", true);
    var _on_open_handle = __ext_core_function_register(_on_open, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _on_open_handle);

    // param: _on_message, type: Function
    if (!is_callable(_on_message)) show_error($"{_GMFUNCTION_} :: _on_message expected callable type", true);
    var _on_message_handle = __ext_core_function_register(_on_message, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _on_message_handle);

    // param: _on_close, type: Function
    if (!is_callable(_on_close)) show_error($"{_GMFUNCTION_} :: _on_close expected callable type", true);
    var _on_close_handle = __ext_core_function_register(_on_close, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _on_close_handle);

    var __return_value__ = __uws_client_connect(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _connection
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Bool} _binary
 * @returns {Real}
 */
function uws_send(_connection, _data, _offset, _size, _binary)
{
    var __available__ = __GMuWebSockets_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _connection, type: Int32
    if (!is_numeric(_connection)) show_error($"{_GMFUNCTION_} :: _connection expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _connection);

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMuWebSockets_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _binary, type: Bool
    if (!is_bool(_binary)) show_error($"{_GMFUNCTION_} :: _binary expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _binary);

    var __return_value__ = __uws_send(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function uws_send_text (no wrapper is required)


// Skipping function uws_ping (no wrapper is required)


// Skipping function uws_close (no wrapper is required)


// Skipping function uws_terminate (no wrapper is required)


/**
 * @param {Real} _connection
 * @returns {Enum.UwsConnectionState}
 */
function uws_get_state(_connection)
{
    var __available__ = __GMuWebSockets_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __uws_get_state(_connection, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Real} _connection
 * @returns {Enum.UwsConnectionKind}
 */
function uws_get_kind(_connection)
{
    var __available__ = __GMuWebSockets_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __uws_get_kind(_connection, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

// Skipping function uws_get_server (no wrapper is required)


// Skipping function uws_get_address (no wrapper is required)


// Skipping function uws_get_buffered_amount (no wrapper is required)


/**
 * @param {Real} _message
 * @param {Id.Buffer} _dest
 * @param {Real} _offset
 * @returns {Real}
 */
function uws_message_read(_message, _dest, _offset)
{
    var __available__ = __GMuWebSockets_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _message, type: Int32
    if (!is_numeric(_message)) show_error($"{_GMFUNCTION_} :: _message expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _message);

    // param: _dest, type: Buffer
    if (!buffer_exists(_dest)) show_error($"{_GMFUNCTION_} :: _dest expected Id.Buffer", true);
    __GMuWebSockets_queue_buffer(buffer_get_address(_dest), buffer_get_size(_dest));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __uws_message_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function uws_message_free (no wrapper is required)


// Skipping function uws_http_respond (no wrapper is required)


/**
 * @param {Real} _request
 * @param {Real} _status
 * @param {String} _headers
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function uws_http_respond_buffer(_request, _status, _headers, _data, _offset, _size)
{
    var __available__ = __GMuWebSockets_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _request, type: Int32
    if (!is_numeric(_request)) show_error($"{_GMFUNCTION_} :: _request expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _request);

    // param: _status, type: Int32
    if (!is_numeric(_status)) show_error($"{_GMFUNCTION_} :: _status expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _status);

    // param: _headers, type: String
    if (!is_string(_headers)) show_error($"{_GMFUNCTION_} :: _headers expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_headers));
    buffer_write(__args_buffer__, buffer_string, _headers);

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMuWebSockets_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __uws_http_respond_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _request
 * @param {Id.Buffer} _dest
 * @param {Real} _offset
 * @returns {Real}
 */
function uws_http_read_body(_request, _dest, _offset)
{
    var __available__ = __GMuWebSockets_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _request, type: Int32
    if (!is_numeric(_request)) show_error($"{_GMFUNCTION_} :: _request expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _request);

    // param: _dest, type: Buffer
    if (!buffer_exists(_dest)) show_error($"{_GMFUNCTION_} :: _dest expected Id.Buffer", true);
    __GMuWebSockets_queue_buffer(buffer_get_address(_dest), buffer_get_size(_dest));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __uws_http_read_body(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function uws_http_get_header (no wrapper is required)


/// @ignore
function __GMuWebSockets_get_decoders()
{
    static __decoders__ = [
        __UwsServerSettings_decode,
        __UwsClientSettings_decode,
        __UwsOpenEvent_decode,
        __UwsMessageEvent_decode,
        __UwsCloseEvent_decode,
        __UwsHttpRequest_decode,
        __UwsStats_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMuWebSockets_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(__GMuWebSockets_invocation_handler, __GMuWebSockets_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMuWebSockets_is_available()
{
    static __available__ = extension_exists("GMuWebSockets");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export UwsError, UwsConnectionKind, UwsConnectionState, UwsCloseCode, UwsServerSettings, UwsClientSettings, UwsOpenEvent, UwsMessageEvent, UwsCloseEvent, UwsHttpRequest, UwsStats, uws_get_stats, uws_server_listen, uws_http_listen, uws_server_on_request, uws_server_broadcast, uws_server_publish, uws_client_connect, uws_send, uws_get_state, uws_get_kind, uws_message_read, uws_http_respond_buffer, uws_http_read_body
