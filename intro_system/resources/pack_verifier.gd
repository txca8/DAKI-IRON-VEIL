class_name PackVerifier
extends Node
## SHA-256 is computed incrementally on the main thread to remain compatible
## with exports that do not enable threads.

signal progress(bytes_done: int, bytes_total: int)
signal finished(ok: bool, digest: String, error: String)

const CHUNK_SIZE := 1024 * 1024

func verify_file(path: String, expected_sha256: String) -> Dictionary:
    if not FileAccess.file_exists(path):
        return {"ok": false, "error": "File does not exist."}
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        return {"ok": false, "error": "Cannot open file: %s" % error_string(FileAccess.get_open_error())}
    var total := file.get_length()
    var done := 0
    var context := HashingContext.new()
    var err := context.start(HashingContext.HASH_SHA256)
    if err != OK:
        file.close()
        return {"ok": false, "error": "SHA-256 initialization failed."}
    while done < total:
        var chunk := file.get_buffer(mini(CHUNK_SIZE, total - done))
        if chunk.is_empty():
            file.close()
            return {"ok": false, "error": "Unexpected end of file while hashing."}
        context.update(chunk)
        done += chunk.size()
        progress.emit(done, total)
        await get_tree().process_frame
    file.close()
    var digest := context.finish().hex_encode()
    var ok := digest.to_lower() == expected_sha256.to_lower()
    return {"ok": ok, "digest": digest, "error": "" if ok else "SHA-256 mismatch."}
