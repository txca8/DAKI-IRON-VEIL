class_name ProfileIcons
extends RefCounted
## Vector icons for the profile screen. Each one is SVG source drawn on a
## 24x24 grid and rasterised once at the size and colour asked for, so it
## stays sharp on any screen and needs no imported image files.

const SHAPES := {
	&"home": '<path d="M3 11.5 12 4l9 7.5"/><path d="M5.5 10v10h4.5v-6h4v6h4.5V10"/>',
	&"user": '<circle cx="12" cy="8" r="4"/><path d="M4 21c0-4.2 3.6-7 8-7s8 2.8 8 7"/>',
	&"rifle": '<path d="M2 11.5h9.5l1.2-2h6.3l1 2H22v3h-7.5l-1 3.5h-3.2l-.8-3.5H2z"/><path d="M7 11.5v3"/>',
	&"crosshair": '<circle cx="12" cy="12" r="7.5"/><path d="M12 2.5v5M12 16.5v5M2.5 12h5M16.5 12h5"/><circle cx="12" cy="12" r="1" fill="%s"/>',
	&"percent": '<circle cx="7" cy="7" r="2.6"/><circle cx="17" cy="17" r="2.6"/><path d="M19 5 5 19"/>',
	&"bullseye": '<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="5.2"/><circle cx="12" cy="12" r="1.6" fill="%s"/>',
	&"target": '<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="5"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3"/>',
	&"heart": '<path d="M12 20.5s-8-5-8-10.8A4.4 4.4 0 0 1 12 7a4.4 4.4 0 0 1 8 2.7c0 5.8-8 10.8-8 10.8z"/><path d="m12.2 7.2-2 3.6 3 2-2.2 3.8"/>',
	&"clock": '<circle cx="12" cy="12" r="9"/><path d="M12 6.8V12l3.6 2.2"/>',
	&"plus": '<circle cx="12" cy="12" r="9"/><path d="M12 7.5v9M7.5 12h9"/>',
	&"flag": '<path d="M5.5 21V3.8"/><path d="M5.5 4.5h12.5l-2.6 3.9 2.6 3.9H5.5"/>',
	&"flame": '<path d="M12 3c.8 4 5.5 5.6 5.5 10.4a5.5 5.5 0 0 1-11 0c0-2.2 1-3.8 2.2-5 .1 2 .9 2.8 2.1 2.8C10.6 8.5 10.8 5.6 12 3z"/>',
	&"star": '<path d="m12 3 2.8 5.9 6.2.8-4.6 4.3 1.2 6.3L12 17.3 6.4 20.3l1.2-6.3L3 9.7l6.2-.8z"/>',
	&"back": '<path d="m15 5-7 7 7 7"/>',
	&"hex": '<path d="M12 2.5 20.5 7v10L12 21.5 3.5 17V7z"/><path d="M12 6 17 8.8v6.4L12 18l-5-2.8V8.8z" opacity=".55"/>',
}

static var _cache := {}


## The icon `id` as a square texture of `px` pixels (drawn at double that, for
## sharp edges when scaled down), in `color`.
static func texture(id: StringName, px: int, color: Color = Color.WHITE) -> ImageTexture:
	var key := "%s/%d/%s" % [id, px, color.to_html()]
	if _cache.has(key):
		return _cache[key]
	var hex := "#" + color.to_html(false)
	var body: String = SHAPES.get(id, "")
	if body.contains("%s"):
		body = body % hex
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="%s" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">%s</svg>' % [hex, body]
	var image := Image.new()
	if image.load_svg_from_string(svg, float(px * 2) / 24.0) != OK:
		image = Image.create_empty(px, px, false, Image.FORMAT_RGBA8)
	var tex := ImageTexture.create_from_image(image)
	_cache[key] = tex
	return tex


## A square TextureRect showing the icon at `px` logical pixels.
static func rect(id: StringName, px: int, color: Color = Color.WHITE) -> TextureRect:
	var r := TextureRect.new()
	r.texture = texture(id, px, color)
	r.custom_minimum_size = Vector2(px, px)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r
