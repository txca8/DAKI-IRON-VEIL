extends GutTest

const VALID := {
    "schema_version": 1,
    "manifest_version": 3,
    "game_version": "1.0.0",
    "packs": [{
        "id": "maps",
        "version": "1.2.0",
        "url": "https://example.invalid/maps.pck",
        "sha256": "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef",
        "size": 1234,
        "min_game_version": "1.0.0"
    }]
}

func test_valid_manifest_is_accepted() -> void:
    var result := PackManifest.parse_text(JSON.stringify(VALID))
    assert_true(result.ok)
    assert_eq(result.manifest.packs.size(), 1)
    assert_eq(result.manifest.packs[0].id, "maps")

func test_http_pack_url_is_rejected() -> void:
    var data: Dictionary = VALID.duplicate(true)
    data.packs[0].url = "http://example.invalid/maps.pck"
    var result := PackManifest.parse_text(JSON.stringify(data))
    assert_false(result.ok)

func test_duplicate_pack_ids_are_rejected() -> void:
    var data: Dictionary = VALID.duplicate(true)
    data.packs.append(data.packs[0].duplicate(true))
    var result := PackManifest.parse_text(JSON.stringify(data))
    assert_false(result.ok)

func test_bad_sha256_is_rejected() -> void:
    var data: Dictionary = VALID.duplicate(true)
    data.packs[0].sha256 = "not-a-hash"
    var result := PackManifest.parse_text(JSON.stringify(data))
    assert_false(result.ok)

func test_unknown_schema_is_rejected() -> void:
    var data: Dictionary = VALID.duplicate(true)
    data.schema_version = 99
    var result := PackManifest.parse_text(JSON.stringify(data))
    assert_false(result.ok)
