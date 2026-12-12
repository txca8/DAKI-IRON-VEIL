extends Node
## Renders DAKI store artwork from the supplied official key-art reference.
## Run with: godot --path . res://tools/store_art.tscn

const BRAND_IMAGE := "res://branding/daki_iron_veil_key_art_reference.png"
const OUT := "res://docs/release/art/"

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var full := Image.new()
	var err := full.load(ProjectSettings.globalize_path(BRAND_IMAGE))
	if err != OK:
		push_error("DAKI key art could not be loaded: %s" % error_string(err))
		get_tree().quit(1)
		return
	full.convert(Image.FORMAT_RGBA8)
	_save(full, 512, OUT + "daki-icon-512.png")
	_save(full, 192, "res://art/icon/daki_main_192.png")
	_save(full, 432, "res://art/icon/daki_adaptive_foreground_432.png")
	await _feature_graphic(full)
	get_tree().quit()

func _save(src: Image, size: int, path: String) -> void:
	var img := src.duplicate() as Image
	img.resize(size, size, Image.INTERPOLATE_LANCZOS)
	img.save_png(path)
	print("saved ", path)

## 1024 × 500 feature graphic: DAKI key art on a dark branded background.
func _feature_graphic(icon: Image) -> void:
	get_window().size = Vector2i(1024, 500)
	var layer := CanvasLayer.new()
	add_child(layer)
	var bg := ColorRect.new()
	bg.color = Color("0c080c")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)
	var mark := TextureRect.new()
	var art := icon.duplicate() as Image
	art.resize(430, 430, Image.INTERPOLATE_LANCZOS)
	mark.texture = ImageTexture.create_from_image(art)
	mark.position = Vector2(35, 35)
	mark.size = Vector2(430, 430)
	mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	layer.add_child(mark)
	var title := Label.new()
	title.text = "IONFALL"
	title.position = Vector2(500, 155)
	title.size = Vector2(490, 90)
	title.add_theme_font_size_override("font_size", 52)
	title.add_theme_color_override("font_color", Color("f0e8e8"))
	layer.add_child(title)
	var publisher := Label.new()
	publisher.text = "DAKI Studios"
	publisher.position = Vector2(505, 255)
	publisher.size = Vector2(450, 48)
	publisher.add_theme_font_size_override("font_size", 27)
	publisher.add_theme_color_override("font_color", Color("df3038"))
	layer.add_child(publisher)
	await RenderingServer.frame_post_draw
	var shot := get_viewport().get_texture().get_image()
	shot.resize(1024, 500, Image.INTERPOLATE_LANCZOS)
	shot.save_png(OUT + "daki-feature-graphic.png")
	print("saved ", OUT + "daki-feature-graphic.png")
