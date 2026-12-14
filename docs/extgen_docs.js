/**
 * @function_partial uws_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial uws_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial uws_shutdown
 * @function_end
 */

/**
 * @function_partial uws_get_stats
 * @returns {Struct.UwsStats}
 * @function_end
 */

/**
 * @function_partial uws_server_listen
 * @param {Struct.UwsServerSettings} [settings]
 * @param {Function} on_open
 * @param {Function} on_message
 * @param {Function} on_close
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_http_listen
 * @param {Struct.UwsServerSettings} [settings]
 * @param {Function} on_request
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_server_on_request
 * @param {Real} server
 * @param {Function} on_request
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_server_close
 * @param {Real} server
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_server_get_port
 * @param {Real} server
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_server_get_connection_count
 * @param {Real} server
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_server_broadcast
 * @param {Real} server
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @param {Bool} binary
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_server_broadcast_text
 * @param {Real} server
 * @param {String} text
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_subscribe
 * @param {Real} connection
 * @param {String} topic
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_unsubscribe
 * @param {Real} connection
 * @param {String} topic
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_is_subscribed
 * @param {Real} connection
 * @param {String} topic
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial uws_server_publish
 * @param {Real} server
 * @param {String} topic
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @param {Bool} binary
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_server_publish_text
 * @param {Real} server
 * @param {String} topic
 * @param {String} text
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_server_get_subscriber_count
 * @param {Real} server
 * @param {String} topic
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_client_connect
 * @param {String} url
 * @param {Struct.UwsClientSettings} [settings]
 * @param {Function} on_open
 * @param {Function} on_message
 * @param {Function} on_close
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_send
 * @param {Real} connection
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @param {Bool} binary
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_send_text
 * @param {Real} connection
 * @param {String} text
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_ping
 * @param {Real} connection
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_close
 * @param {Real} connection
 * @param {Real} code
 * @param {String} reason
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_terminate
 * @param {Real} connection
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_get_state
 * @param {Real} connection
 * @returns {Enum.UwsConnectionState}
 * @function_end
 */

/**
 * @function_partial uws_get_kind
 * @param {Real} connection
 * @returns {Enum.UwsConnectionKind}
 * @function_end
 */

/**
 * @function_partial uws_get_server
 * @param {Real} connection
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_get_address
 * @param {Real} connection
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial uws_get_buffered_amount
 * @param {Real} connection
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_message_read
 * @param {Real} message
 * @param {Buffer} dest
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_message_free
 * @param {Real} message
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_http_respond
 * @param {Real} request
 * @param {Real} status
 * @param {String} headers
 * @param {String} body
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_http_respond_buffer
 * @param {Real} request
 * @param {Real} status
 * @param {String} headers
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_http_read_body
 * @param {Real} request
 * @param {Buffer} dest
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial uws_http_get_header
 * @param {Real} request
 * @param {String} name
 * @returns {String}
 * @function_end
 */

/**
 * @struct_partial UwsServerSettings
 * @member {Real} [port]
 * @member {String} [host]
 * @member {String} [path]
 * @member {Real} [max_payload]
 * @member {Real} [idle_timeout]
 * @member {Real} [max_backpressure]
 * @member {Bool} [close_on_backpressure_limit]
 * @member {Bool} [send_pings]
 * @member {Real} [max_body]
 * @member {Real} [request_timeout]
 * @struct_end
 */

/**
 * @struct_partial UwsClientSettings
 * @member {Real} [max_payload]
 * @member {Real} [connect_timeout]
 * @member {String} [protocol]
 * @member {String} [headers]
 * @struct_end
 */

/**
 * @struct_partial UwsOpenEvent
 * @member {Real} connection
 * @member {Real} server
 * @member {String} address
 * @member {String} url
 * @member {String} query
 * @member {String} protocol
 * @member {String} headers
 * @struct_end
 */

/**
 * @struct_partial UwsMessageEvent
 * @member {Real} connection
 * @member {Real} server
 * @member {Bool} binary
 * @member {Real} size
 * @member {String} text
 * @member {Real} message
 * @struct_end
 */

/**
 * @struct_partial UwsCloseEvent
 * @member {Real} connection
 * @member {Real} server
 * @member {Real} code
 * @member {String} reason
 * @member {Bool} was_open
 * @struct_end
 */

/**
 * @struct_partial UwsHttpRequest
 * @member {Real} request
 * @member {Real} server
 * @member {String} method
 * @member {String} url
 * @member {String} query
 * @member {String} headers
 * @member {String} body
 * @member {Real} body_size
 * @member {String} address
 * @struct_end
 */

/**
 * @struct_partial UwsStats
 * @member {Real} servers
 * @member {Real} server_connections
 * @member {Real} client_connections
 * @member {Real} messages_in
 * @member {Real} messages_out
 * @member {Real} bytes_in
 * @member {Real} bytes_out
 * @member {Real} http_requests
 * @member {Real} pending_messages
 * @member {Real} pending_requests
 * @struct_end
 */

/**
 * @enum_partial UwsError
 * @member Ok
 * @member InvalidArgument
 * @member InvalidHandle
 * @member ListenFailed
 * @member NotConnected
 * @member Unsupported
 * @member TooLarge
 * @member ShutDown
 * @member Timeout
 * @enum_end
 */

/**
 * @enum_partial UwsConnectionKind
 * @member None
 * @member Server
 * @member Client
 * @enum_end
 */

/**
 * @enum_partial UwsConnectionState
 * @member Closed
 * @member Connecting
 * @member Open
 * @member Closing
 * @enum_end
 */

/**
 * @enum_partial UwsCloseCode
 * @member Normal
 * @member GoingAway
 * @member ProtocolError
 * @member UnsupportedData
 * @member NoStatus
 * @member Abnormal
 * @member InvalidPayload
 * @member PolicyViolation
 * @member MessageTooBig
 * @member InternalError
 * @enum_end
 */

