class_name NativeParityFight
extends RefCounted
## Shared deterministic fight setup and command generation for native parity,
## GUT regression tests and the standalone CI benchmark.

const CommandScript := preload("res://game/command_script.gd")


## A scripted fight for SimWorld runs that must repeat exactly: count
## players on world with every primary, lag compensation on. Returns the
## per-player command scripts for fight_commands().
static func start_fight(world: SimWorld, count: int) -> Dictionary:
	world.lag_compensation = true
	var inputs := {}
	for i in count:
		world.add_player(i + 1, Loadouts.make(i % Loadouts.PRIMARIES.size()), "P%d" % i, false)
		inputs[i + 1] = CommandScript.new()
	return inputs


## Tick t's commands: each player aims near another one's chest (changing
## every 2 s), strafes, crouches now and then, holds and presses fire and claims a view
## tick 3-9 ticks back, as a client would (SimWorld clamps it).
static func fight_commands(world: SimWorld, inputs: Dictionary, t: int) -> Dictionary:
	var commands := {}
	var count := inputs.size()
	for id: int in inputs:
		var s := world.get_player(id).state
		var input: CommandScript = inputs[id]
		@warning_ignore("integer_division")
		var other := world.get_player((id + t / 120) % count + 1)
		if other == world.get_player(id):
			other = world.get_player(id % count + 1)
		var d := other.state.position + Vector3(0, 1.1, 0) - s.position - Vector3(0, 1.6, 0)
		input.yaw = atan2(-d.x, -d.z) + 0.04 * sin(t * 0.07 + id)
		input.pitch = atan2(d.y, Vector2(d.x, d.z).length())
		var held := PlayerCommand.Held.FIRE
		@warning_ignore("integer_division")
		if (t / 90 + id) % 4 == 0:
			held |= PlayerCommand.Held.CROUCH
		# Semi-automatic guns (Scatter Gun, pistol) need a press per shot.
		var press := [PlayerCommand.Action.FIRE] if (t + id) % 20 == 0 else []
		if t % 150 == id:
			press.append(PlayerCommand.Action.RELOAD)
		var command := input.cmd(world.tick, Vector2(sin(t * 0.02 + id * 1.7), 0.0), held, press)
		command.view_tick = world.tick - 3.0 - (id % 7) * 0.93
		commands[id] = command
	return commands
