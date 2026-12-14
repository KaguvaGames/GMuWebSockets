cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: uNetworking's uWebSockets (header-only C++) + uSockets (C), vendored from source.
#
#  - uWebSockets  v20.81.0  third_party/uWebSockets/src   (Apache-2.0)
#  - uSockets     v0.8.8    third_party/uSockets/src      (Apache-2.0)
#  - libuv        v1.53.0   third_party/libuv             (MIT; Windows only: uSockets' event loop there)
#
# Everything is compiled into the extension's own library: nothing extra to ship next to it.
# Built without TLS (LIBUS_NO_SSL) and without permessage-deflate (UWS_NO_ZLIB): no OpenSSL / zlib dependency.
# Linux / Android use epoll, macOS / iOS kqueue, Windows libuv (IOCP).
# =============================================================================

enable_language(C)

set(_TP "${CMAKE_CURRENT_LIST_DIR}")
set(_EXT_TP_RUNTIME_DLLS "")

add_library(ext_third_party INTERFACE)

set(_UWS_DEFS
  LIBUS_NO_SSL
  UWS_NO_ZLIB
  UWS_HTTPRESPONSE_NO_WRITEMARK)

target_include_directories(ext_third_party SYSTEM INTERFACE "${_TP}/uWebSockets/src" "${_TP}/uSockets/src")
target_compile_definitions(ext_third_party INTERFACE ${_UWS_DEFS})

# ---- uSockets: an OBJECT library (its own warning level), its objects go into our shared or static library ----
add_library(ext_usockets OBJECT
  "${_TP}/uSockets/src/bsd.c"
  "${_TP}/uSockets/src/context.c"
  "${_TP}/uSockets/src/loop.c"
  "${_TP}/uSockets/src/socket.c"
  "${_TP}/uSockets/src/udp.c"
  "${_TP}/uSockets/src/eventing/epoll_kqueue.c"
  "${_TP}/uSockets/src/eventing/libuv.c")
set_target_properties(ext_usockets PROPERTIES C_STANDARD 11 POSITION_INDEPENDENT_CODE ON)
target_include_directories(ext_usockets PRIVATE "${_TP}/uSockets/src")
target_compile_definitions(ext_usockets PRIVATE ${_UWS_DEFS})
if(MSVC)
  target_compile_options(ext_usockets PRIVATE /W1)
  target_compile_definitions(ext_usockets PRIVATE _CRT_SECURE_NO_WARNINGS _WINSOCK_DEPRECATED_NO_WARNINGS)
else()
  target_compile_options(ext_usockets PRIVATE -w)
endif()

if(WIN32)
  # ---- libuv (static) for uSockets on Windows ----
  set(LIBUV_BUILD_SHARED OFF CACHE BOOL "" FORCE)
  set(LIBUV_BUILD_TESTS OFF CACHE BOOL "" FORCE)
  set(LIBUV_BUILD_BENCH OFF CACHE BOOL "" FORCE)
  set(LIBUV_BUILD_DOCS OFF CACHE BOOL "" FORCE)
  add_subdirectory("${_TP}/libuv" "${CMAKE_BINARY_DIR}/libuv" EXCLUDE_FROM_ALL)
  target_compile_options(uv_a PRIVATE $<$<C_COMPILER_ID:MSVC>:/w>)   # third-party code: its warnings are not ours
  target_include_directories(ext_usockets PRIVATE "${_TP}/libuv/include")
  target_compile_definitions(ext_usockets PRIVATE LIBUS_USE_LIBUV)
  target_include_directories(ext_third_party SYSTEM INTERFACE "${_TP}/libuv/include")
  target_compile_definitions(ext_third_party INTERFACE LIBUS_USE_LIBUV)
  target_link_libraries(ext_third_party INTERFACE uv_a ws2_32 iphlpapi userenv dbghelp ole32 shell32 advapi32 user32)
endif()

target_sources(${PROJECT_NAME} PRIVATE $<TARGET_OBJECTS:ext_usockets>)

if(UNIX AND NOT APPLE)
  find_package(Threads REQUIRED)
  target_link_libraries(ext_third_party INTERFACE Threads::Threads)
endif()

set(EXT_TP_RUNTIME_DLLS "${_EXT_TP_RUNTIME_DLLS}" PARENT_SCOPE)
