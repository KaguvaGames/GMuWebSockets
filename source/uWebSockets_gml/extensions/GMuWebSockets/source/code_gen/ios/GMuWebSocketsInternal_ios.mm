// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMuWebSocketsInternal_ios.h"
#import "native/GMuWebSocketsInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMuWebSocketsInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMuWebSocketsInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__uws_get_version
{
    return __EXT_NATIVE__uws_get_version();
}
- (char*)__EXT_NATIVE__uws_last_error
{
    return __EXT_NATIVE__uws_last_error();
}
- (double)__EXT_NATIVE__uws_shutdown
{
    return __EXT_NATIVE__uws_shutdown();
}
- (double)__EXT_NATIVE__uws_get_stats:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__uws_get_stats(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__uws_server_listen:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__uws_server_listen(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__uws_http_listen:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__uws_http_listen(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__uws_server_on_request:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__uws_server_on_request(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__uws_server_close:(double)server
{
    return __EXT_NATIVE__uws_server_close(server);
}
- (double)__EXT_NATIVE__uws_server_get_port:(double)server
{
    return __EXT_NATIVE__uws_server_get_port(server);
}
- (double)__EXT_NATIVE__uws_server_get_connection_count:(double)server
{
    return __EXT_NATIVE__uws_server_get_connection_count(server);
}
- (double)__EXT_NATIVE__uws_server_broadcast:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__uws_server_broadcast(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__uws_server_broadcast_text:(double)server arg1:(char*)text
{
    return __EXT_NATIVE__uws_server_broadcast_text(server, text);
}
- (double)__EXT_NATIVE__uws_subscribe:(double)connection arg1:(char*)topic
{
    return __EXT_NATIVE__uws_subscribe(connection, topic);
}
- (double)__EXT_NATIVE__uws_unsubscribe:(double)connection arg1:(char*)topic
{
    return __EXT_NATIVE__uws_unsubscribe(connection, topic);
}
- (double)__EXT_NATIVE__uws_is_subscribed:(double)connection arg1:(char*)topic
{
    return __EXT_NATIVE__uws_is_subscribed(connection, topic);
}
- (double)__EXT_NATIVE__uws_server_publish:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__uws_server_publish(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__uws_server_publish_text:(double)server arg1:(char*)topic arg2:(char*)text
{
    return __EXT_NATIVE__uws_server_publish_text(server, topic, text);
}
- (double)__EXT_NATIVE__uws_server_get_subscriber_count:(double)server arg1:(char*)topic
{
    return __EXT_NATIVE__uws_server_get_subscriber_count(server, topic);
}
- (double)__EXT_NATIVE__uws_client_connect:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__uws_client_connect(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__uws_send:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__uws_send(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__uws_send_text:(double)connection arg1:(char*)text
{
    return __EXT_NATIVE__uws_send_text(connection, text);
}
- (double)__EXT_NATIVE__uws_ping:(double)connection
{
    return __EXT_NATIVE__uws_ping(connection);
}
- (double)__EXT_NATIVE__uws_close:(double)connection arg1:(double)code arg2:(char*)reason
{
    return __EXT_NATIVE__uws_close(connection, code, reason);
}
- (double)__EXT_NATIVE__uws_terminate:(double)connection
{
    return __EXT_NATIVE__uws_terminate(connection);
}
- (double)__EXT_NATIVE__uws_get_state:(double)connection arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__uws_get_state(connection, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__uws_get_kind:(double)connection arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__uws_get_kind(connection, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__uws_get_server:(double)connection
{
    return __EXT_NATIVE__uws_get_server(connection);
}
- (char*)__EXT_NATIVE__uws_get_address:(double)connection
{
    return __EXT_NATIVE__uws_get_address(connection);
}
- (double)__EXT_NATIVE__uws_get_buffered_amount:(double)connection
{
    return __EXT_NATIVE__uws_get_buffered_amount(connection);
}
- (double)__EXT_NATIVE__uws_message_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__uws_message_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__uws_message_free:(double)message
{
    return __EXT_NATIVE__uws_message_free(message);
}
- (double)__EXT_NATIVE__uws_http_respond:(double)request arg1:(double)status arg2:(char*)headers arg3:(char*)body
{
    return __EXT_NATIVE__uws_http_respond(request, status, headers, body);
}
- (double)__EXT_NATIVE__uws_http_respond_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__uws_http_respond_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__uws_http_read_body:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__uws_http_read_body(__arg_buffer, __arg_buffer_length);
}
- (char*)__EXT_NATIVE__uws_http_get_header:(double)request arg1:(char*)name
{
    return __EXT_NATIVE__uws_http_get_header(request, name);
}
- (double)__EXT_NATIVE__GMuWebSockets_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMuWebSockets_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMuWebSockets_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMuWebSockets_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

