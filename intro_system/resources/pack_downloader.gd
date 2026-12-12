class_name PackDownloader
extends Node
## Main-thread HTTPClient downloader. Supports byte-range continuation only
## when the server returns a valid 206 + Content-Range and a matching ETag.
## No worker threads are used.

signal progress(pack_id: String, received: int, total: int)
signal status_changed(message: String)

const MAX_REDIRECTS := 5

func download_pack(pack: Dictionary, part_path: String) -> Dictionary:
    var url := str(pack.get("url", ""))
    if not url.begins_with("https://"):
        return {"ok": false, "error": "Only HTTPS pack URLs are accepted."}
    var meta_path := part_path + ".meta"
    var expected_size := int(pack.get("size", -1))
    var meta: Dictionary = {}
    if FileAccess.file_exists(meta_path):
        var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(meta_path))
        if parsed is Dictionary:
            meta = parsed
    var existing := 0
    if FileAccess.file_exists(part_path):
        var existing_file := FileAccess.open(part_path, FileAccess.READ)
        if existing_file != null:
            existing = int(existing_file.get_length())
            existing_file.close()
    var can_resume := (
        existing > 0
        and int(meta.get("size", -1)) == expected_size
        and str(meta.get("url", "")) == url
        and not str(meta.get("etag", "")).is_empty()
    )
    if not can_resume and existing > 0:
        DirAccess.remove_absolute(ProjectSettings.globalize_path(part_path))
        existing = 0
    var headers := PackedStringArray(["User-Agent: IONFALL-ResourceManager/1"])
    if can_resume:
        headers.append("Range: bytes=%d-" % existing)
        headers.append("If-Range: %s" % str(meta.etag))
    var current_url := url
    var redirects := 0
    while true:
        var parsed_url := _parse_https_url(current_url)
        if not parsed_url.ok:
            return {"ok": false, "error": parsed_url.error}
        var client := HTTPClient.new()
        var tls := TLSOptions.client()
        var err := client.connect_to_host(parsed_url.host, parsed_url.port, tls)
        if err != OK:
            return {"ok": false, "error": "Connection setup failed: %s" % error_string(err)}
        var connect_deadline := Time.get_ticks_msec() + 20000
        while client.get_status() == HTTPClient.STATUS_RESOLVING or client.get_status() == HTTPClient.STATUS_CONNECTING:
            client.poll()
            if Time.get_ticks_msec() > connect_deadline:
                client.close()
                return {"ok": false, "error": "HTTPS connection timed out."}
            await get_tree().process_frame
        if client.get_status() != HTTPClient.STATUS_CONNECTED:
            client.close()
            return {"ok": false, "error": "HTTPS connection failed."}
        err = client.request(HTTPClient.METHOD_GET, parsed_url.path, headers)
        if err != OK:
            client.close()
            return {"ok": false, "error": "HTTP request failed: %s" % error_string(err)}
        var response_deadline := Time.get_ticks_msec() + 30000
        while client.get_status() == HTTPClient.STATUS_REQUESTING:
            client.poll()
            if Time.get_ticks_msec() > response_deadline:
                client.close()
                return {"ok": false, "error": "HTTP request timed out."}
            await get_tree().process_frame
        while not client.has_response():
            client.poll()
            if Time.get_ticks_msec() > response_deadline:
                client.close()
                return {"ok": false, "error": "HTTP response timed out."}
            await get_tree().process_frame
        var code := client.get_response_code()
        var response_headers := client.get_response_headers()
        var location := _header(response_headers, "location")
        if code in [301, 302, 303, 307, 308] and not location.is_empty():
            client.close()
            redirects += 1
            if redirects > MAX_REDIRECTS:
                return {"ok": false, "error": "Too many redirects."}
            current_url = location if location.begins_with("https://") else "https://%s%s" % [parsed_url.host, location]
            if not current_url.begins_with("https://"):
                return {"ok": false, "error": "Redirect left HTTPS."}
            continue
        var etag := _header(response_headers, "etag")
        var response_length := client.get_response_body_length()
        if code == 416 and can_resume:
            client.close()
            DirAccess.remove_absolute(ProjectSettings.globalize_path(part_path))
            DirAccess.remove_absolute(ProjectSettings.globalize_path(meta_path))
            return await download_pack(pack, part_path)
        if can_resume and code == 206:
            var content_range := _header(response_headers, "content-range")
            var range_regex := RegEx.new()
            range_regex.compile("^bytes ([0-9]+)-([0-9]+)/([0-9]+)$")
            var range_match := range_regex.search(content_range)
            var range_valid := (
                range_match != null
                and int(range_match.get_string(1)) == existing
                and int(range_match.get_string(2)) >= existing
                and int(range_match.get_string(3)) == expected_size
            )
            if not range_valid or etag != str(meta.etag):
                client.close()
                return {"ok": false, "error": "Server returned an invalid Range response; partial file retained."}
        elif code == 200:
            existing = 0
            var truncate := FileAccess.open(part_path, FileAccess.WRITE)
            if truncate == null:
                client.close()
                return {"ok": false, "error": "Cannot create partial pack file."}
            truncate.close()
        else:
            client.close()
            return {"ok": false, "error": "Unexpected HTTP status %d." % code}
        var file := FileAccess.open(part_path, FileAccess.READ_WRITE if FileAccess.file_exists(part_path) else FileAccess.WRITE)
        if file == null:
            client.close()
            return {"ok": false, "error": "Cannot open partial pack file."}
        file.seek_end()
        var received := existing
        var pending_flush := 0
        var total := expected_size if expected_size >= 0 else (response_length + existing if response_length >= 0 else -1)
        var save_meta := {"url": url, "size": expected_size, "etag": etag}
        AtomicFile.write_text(meta_path, JSON.stringify(save_meta))
        var body_deadline := Time.get_ticks_msec() + 30000
        while client.get_status() == HTTPClient.STATUS_BODY or client.get_status() == HTTPClient.STATUS_CONNECTED:
            client.poll()
            var chunk := client.read_response_body_chunk()
            if not chunk.is_empty():
                body_deadline = Time.get_ticks_msec() + 30000
                file.store_buffer(chunk)
                received += chunk.size()
                pending_flush += chunk.size()
                if pending_flush >= 1024 * 1024:
                    file.flush()
                    pending_flush = 0
                progress.emit(str(pack.id), received, total)
            if client.get_status() == HTTPClient.STATUS_CONNECTED and chunk.is_empty():
                break
            if Time.get_ticks_msec() > body_deadline:
                file.flush()
                file.close()
                client.close()
                return {"ok": false, "error": "Download stalled; partial data retained for a safe retry."}
            await get_tree().process_frame
        file.flush()
        file.close()
        client.close()
        if expected_size >= 0 and received != expected_size:
            return {"ok": false, "error": "Downloaded size mismatch (%d/%d); partial file retained." % [received, expected_size]}
        return {"ok": true, "path": part_path, "etag": etag, "bytes": received}

func _parse_https_url(url: String) -> Dictionary:
    var regex := RegEx.new()
    regex.compile("^https://([^/:?#]+)(?::([0-9]+))?([^?#]*)(?:\\?([^#]*))?$")
    var match := regex.search(url)
    if match == null:
        return {"ok": false, "error": "Invalid HTTPS URL."}
    var host := match.get_string(1)
    var port := int(match.get_string(2)) if not match.get_string(2).is_empty() else 443
    var path := match.get_string(3)
    if path.is_empty():
        path = "/"
    var query := match.get_string(4)
    if not query.is_empty():
        path += "?" + query
    return {"ok": true, "host": host, "port": port, "path": path}

func _header(headers: PackedStringArray, key: String) -> String:
    for line in headers:
        var parts := line.split(":", true, 1)
        if parts.size() == 2 and parts[0].strip_edges().to_lower() == key:
            return parts[1].strip_edges()
    return ""
