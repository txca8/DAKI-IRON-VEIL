class_name PlatformCaps
extends RefCounted
## Runtime capabilities. Web pack downloads stay disabled until CORS and
## browser storage have been validated against the production host.

static func is_web() -> bool:
    return OS.has_feature("web")

static func supports_pack_downloads() -> bool:
    return not is_web()

static func supports_persistent_storage() -> bool:
    # Web user:// is backed by browser storage, which can be cleared or quota-limited.
    return not is_web()

static func supports_threads() -> bool:
    return OS.has_feature("threads")

static func platform_name() -> String:
    if OS.has_feature("web"):
        return "web-wasm32"
    if OS.has_feature("android"):
        return "android-arm64"
    if OS.get_name() == "Windows":
        return "windows-x86_64"
    if OS.get_name() == "Linux":
        return "linux-x86_64"
    return OS.get_name().to_lower()
