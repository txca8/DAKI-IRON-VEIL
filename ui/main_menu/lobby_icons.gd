class_name LobbyIcons
extends RefCounted
## The lobby's SVG icons, embedded as strings and rasterised at run time.
## Embedding avoids the editor-import step: raw .svg files are not packed into
## exports unless they are listed in the export filter, which is why icons
## showed up as empty boxes. (The same artwork is in assets/ui/icons/.)
## Godot's SVG renderer ignores <text>, so the coin's "C" is a stroked path.

## name -> [svg source, width, height] (the SVG's own size).
const SVG := {
	"shield": ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 132" width="120" height="132"><polygon points="60,6 110,28 102,86 60,126 18,86 10,28" fill="#0B131B" fill-opacity="0.9" stroke="#2EC5FF" stroke-width="4"/><polygon points="60,15 99,33 93,81 60,115 27,81 21,33" fill="none" stroke="#38BDF8" stroke-opacity="0.45" stroke-width="2"/><polyline points="22,22 60,6 98,22" fill="none" stroke="#7DD3FC" stroke-width="2.5"/></svg>', 120, 132],
	"bp_badge": ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64"><polygon points="32,4 56,16 50,44 32,60 14,44 8,16" fill="#102030" stroke="#2EC5FF" stroke-width="3"/><polygon points="32,15 37,26 49,27 40,35 43,47 32,41 21,47 24,35 15,27 27,26" fill="#38BDF8"/></svg>', 64, 64],
	"tier": ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" width="48" height="48"><polygon points="24,5 43,16 24,28 5,16" fill="#15283B" stroke="#2EC5FF" stroke-width="2.5"/><polyline points="10,25 24,34 38,25" fill="none" stroke="#38BDF8" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><polyline points="13,34 24,41 35,34" fill="none" stroke="#2EC5FF" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/></svg>', 48, 48],
	"clock": ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" width="32" height="32"><circle cx="16" cy="16" r="12" fill="none" stroke="#94A3B8" stroke-width="2.5"/><polyline points="16,9 16,16 21,19" fill="none" stroke="#38BDF8" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/></svg>', 32, 32],
	"coin": ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 36 36" width="36" height="36"><circle cx="18" cy="18" r="15" fill="#F59E0B" stroke="#FDE68A" stroke-width="2"/><path d="M23,13.5 A7.2,7.2 0 1,0 23,22.5" fill="none" stroke="#1E1303" stroke-width="3.2" stroke-linecap="round"/></svg>', 36, 36],
	"gem": ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 36 36" width="36" height="36"><polygon points="18,3 31,11 31,25 18,33 5,25 5,11" fill="#0C2A3E" stroke="#2EC5FF" stroke-width="2.5"/><polygon points="18,9 25,14 25,22 18,27 11,22 11,14" fill="#38BDF8" fill-opacity="0.7"/></svg>', 36, 36],
	"gear": ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" width="32" height="32"><circle cx="16" cy="16" r="5" fill="none" stroke="#E2E8F0" stroke-width="2.4"/><path d="M16,4 L18,7.5 L22,7 L23,11 L26.5,13 L25,16.5 L26.5,20 L23,22 L22,26 L18,25.5 L16,29 L14,25.5 L10,26 L9,22 L5.5,20 L7,16.5 L5.5,13 L9,11 L10,7 L14,7.5 Z" fill="none" stroke="#E2E8F0" stroke-width="2" stroke-linejoin="round"/></svg>', 32, 32],
	"power": ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" width="32" height="32"><line x1="16" y1="5" x2="16" y2="15" stroke="#E2E8F0" stroke-width="2.6" stroke-linecap="round"/><path d="M9.5,8.5 A10,10 0 1,0 22.5,8.5" fill="none" stroke="#E2E8F0" stroke-width="2.6" stroke-linecap="round"/></svg>', 32, 32],
}

static var _cache := {}


## The icon `name` at `px_height` logical pixels tall (rendered at 2x so it
## stays crisp on dense screens). Null for an unknown name.
static func texture(icon_name: String, px_height: float) -> Texture2D:
	if not SVG.has(icon_name):
		return null
	var key := "%s@%d" % [icon_name, int(px_height)]
	if _cache.has(key):
		return _cache[key]
	var def: Array = SVG[icon_name]
	var image := Image.new()
	var factor := maxf(px_height * 2.0 / float(def[2]), 0.05)
	if image.load_svg_from_string(String(def[0]), factor) != OK:
		return null
	var tex := ImageTexture.create_from_image(image)
	_cache[key] = tex
	return tex


## A 512 px painted PNG shown `px_height` tall. If the PNG is missing or not
## imported, the vector icon `fallback` is shown: a card never fails to build.
static func art(path: String, px_height: float, fallback: String) -> TextureRect:
	var painted: Texture2D = null
	if ResourceLoader.exists(path):
		painted = load(path) as Texture2D
	if painted == null:
		push_warning("Lobby art missing: " + path)
		return rect(fallback, px_height)
	var out := rect(fallback, px_height)
	out.texture = painted
	out.custom_minimum_size = Vector2(px_height, px_height)
	return out


## A TextureRect showing the icon, `px_height` tall, ignoring the mouse.
static func rect(icon_name: String, px_height: float) -> TextureRect:
	var def: Array = SVG.get(icon_name, ["", 1, 1])
	var out := TextureRect.new()
	out.texture = texture(icon_name, px_height)
	out.custom_minimum_size = Vector2(px_height * float(def[1]) / float(def[2]), px_height)
	out.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	out.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	out.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return out
