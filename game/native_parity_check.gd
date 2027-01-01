class_name NativeParityCheck
extends Node
## On-device check of the native hitbox rewind (native/, PLAN §3.17): the
## same scripted 8-player, lag-compensated fight in the test arena runs once
## with SimWorld.native_rewind and once on the GDScript path, and every event
## must match. On x86_64 the unit tests prove this; on a phone the engine is
## built with clang, which may fuse multiply-adds the native library doesn't,
## so it's run there too. Prints lines starting "NATIVE_PARITY", with each
## path's time.
##
## Desktop: `godot -- --native-parity` (prints and quits). Android: put
## `--native-parity` in the app's files/launch_args.txt; read the result with
## `adb logcat -s godot`.

signal finished(summary: String)

const PLAYERS := 8
const TICKS := 1800
const SEED := 5
const MOVEMENT := preload("res://data/movement_config.tres")
const ARENA_GAMEPLAY := preload("res://maps/test_arena/gameplay.tscn")


func _ready() -> void:
	if not ClassDB.class_exists(&"HitboxRewindNative"):
		_finish("NATIVE_PARITY skipped: native rewind off on %s" % OS.get_name())
		return
	add_child(ARENA_GAMEPLAY.instantiate())
	# Static world bodies become queryable after the first physics step.
	await get_tree().physics_frame
	await get_tree().physics_frame
	var native := _fight(true)
	var gdscript := _fight(false)
	print("NATIVE_PARITY begin platform=%s build=%s players=%d ticks=%d" % [
		OS.get_name(), BuildInfo.display_string(), PLAYERS, TICKS])
	print("NATIVE_PARITY native_ms=%d gdscript_ms=%d hits=%d events=%d" % [
		native[2], gdscript[2], native[1], native[0].size()])
	var log_a: Array = native[0]
	var log_b: Array = gdscript[0]
	for i in mini(log_a.size(), log_b.size()):
		if log_a[i] != log_b[i]:
			_finish("NATIVE_PARITY FAIL at event %d: native '%s', gdscript '%s'" % [i, log_a[i], log_b[i]])
			return
	if log_a.size() != log_b.size() or native[1] != gdscript[1]:
		_finish("NATIVE_PARITY FAIL: %d vs %d events, %d vs %d hits" % [
			log_a.size(), log_b.size(), native[1], gdscript[1]])
	elif native[1] < 30:
		_finish("NATIVE_PARITY FAIL: only %d hits, too few to compare" % native[1])
	else:
		_finish("NATIVE_PARITY OK")


func _finish(summary: String) -> void:
	print(summary)
	finished.emit(summary)
	queue_free()


## [event log, hit count, elapsed ms] of the scripted fight.
func _fight(native: bool) -> Array:
	var world := SimWorld.new()
	world.configure(SEED, MOVEMENT, TestArenaLayout.spawn_points())
	if not native:
		world.native_rewind = null
	add_child(world)
	var inputs := NativeParityFight.start_fight(world, PLAYERS)
	var log: Array[String] = []
	var hits := 0
	var start := Time.get_ticks_msec()
	for t in TICKS:
		world.step(NativeParityFight.fight_commands(world, inputs, t))
		for e in world.drain_events():
			log.append("%d %s" % [world.tick, e])
			if e.type == "hit":
				hits += 1
	var elapsed := Time.get_ticks_msec() - start
	remove_child(world)
	world.free()
	return [log, hits, elapsed]

