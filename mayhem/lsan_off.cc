// Disable LeakSanitizer at build time (SPEC 6.2 item 15). Upstream builds with
// CMAKE_CXX_VISIBILITY_PRESET=hidden, so the hook must be exported explicitly or the ASan runtime
// never sees it.
extern "C" __attribute__((visibility("default"), used)) int __lsan_is_turned_off() { return 1; }
