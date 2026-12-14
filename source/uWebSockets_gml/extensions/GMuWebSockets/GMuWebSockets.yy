{
  "$GMExtension": "",
  "%Name": "GMuWebSockets",
  "androidactivityinject": null,
  "androidclassname": "GMuWebSockets",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMuWebSockets",
  "copyToTargets": 3035426161732616398,
  "description": "WebSocket servers and clients, pub/sub and an HTTP server (uWebSockets)",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMuWebSockets.ext",
      "final": "uws_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__uws_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__uws_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__uws_get_stats",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_get_stats",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__uws_get_stats",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__uws_server_listen",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_server_listen",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__uws_server_listen",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__uws_http_listen",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_http_listen",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__uws_http_listen",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__uws_server_on_request",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_server_on_request",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__uws_server_on_request",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_server_close",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} server\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_server_close",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_server_close",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_server_get_port",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} server\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_server_get_port",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_server_get_port",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_server_get_connection_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} server\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_server_get_connection_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_server_get_connection_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__uws_server_broadcast",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_server_broadcast",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__uws_server_broadcast",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_server_broadcast_text",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} server\n@param {String} text\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_server_broadcast_text",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_server_broadcast_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_subscribe",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} connection\n@param {String} topic\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_subscribe",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_subscribe",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_unsubscribe",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} connection\n@param {String} topic\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_unsubscribe",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_unsubscribe",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_is_subscribed",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} connection\n@param {String} topic\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_is_subscribed",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_is_subscribed",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__uws_server_publish",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_server_publish",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__uws_server_publish",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_server_publish_text",
          "argCount": 3,
          "args": [
            2,
            1,
            1
          ],
          "documentation": "@param {Real} server\n@param {String} topic\n@param {String} text\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_server_publish_text",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_server_publish_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_server_get_subscriber_count",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} server\n@param {String} topic\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_server_get_subscriber_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_server_get_subscriber_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__uws_client_connect",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_client_connect",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__uws_client_connect",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__uws_send",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_send",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__uws_send",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_send_text",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} connection\n@param {String} text\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_send_text",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_send_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_ping",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} connection\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_ping",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_ping",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_close",
          "argCount": 3,
          "args": [
            2,
            2,
            1
          ],
          "documentation": "@param {Real} connection\n@param {Real} code\n@param {String} reason\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_close",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_close",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_terminate",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} connection\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_terminate",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_terminate",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__uws_get_state",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} connection\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_get_state",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__uws_get_state",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__uws_get_kind",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} connection\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_get_kind",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__uws_get_kind",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_get_server",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} connection\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_get_server",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_get_server",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_get_address",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} connection\n@returns {String}",
          "externalName": "__EXT_NATIVE__uws_get_address",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_get_address",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_get_buffered_amount",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} connection\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_get_buffered_amount",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_get_buffered_amount",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__uws_message_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_message_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__uws_message_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_message_free",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} message\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_message_free",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_message_free",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_http_respond",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            1
          ],
          "documentation": "@param {Real} request\n@param {Real} status\n@param {String} headers\n@param {String} body\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_http_respond",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_http_respond",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__uws_http_respond_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_http_respond_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__uws_http_respond_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__uws_http_read_body",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__uws_http_read_body",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__uws_http_read_body",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "uws_http_get_header",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} request\n@param {String} name\n@returns {String}",
          "externalName": "__EXT_NATIVE__uws_http_get_header",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "uws_http_get_header",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMuWebSockets_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMuWebSockets_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMuWebSockets_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMuWebSockets_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMuWebSockets_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMuWebSockets_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMuWebSockets.dll",
          "name": "GMuWebSockets.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMuWebSockets.dylib",
          "name": "libGMuWebSockets.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMuWebSockets.so",
          "name": "libGMuWebSockets.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMuWebSockets.xcframework",
      "embed": 0,
      "name": "GMuWebSockets.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Apache-2.0",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMuWebSockets",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "uWebSockets",
    "path": "folders/uWebSockets.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}