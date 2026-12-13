extends SceneTree
## Runs a check or tool script once the autoloads exist. Copy to res://tools/launch.gd.
## Godot compiles a -s script before it adds the autoloads, so a
## script that names one, or uses a class that does, fails to compile and stays broken. This one
## names nothing: a frame later it loads the script named after --, then becomes it (its
## _initialize, then its _process each frame). Every -s script runs through it:
##   godot --headless --path godot -s res://tools/launch.gd -- res://tests/data/data_check.gd
## followed by the script's own args, if any.
## The script's own args are OS.get_cmdline_user_args().slice(1).


func _initialize() -> void:
	_become.call_deferred()


func _become() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or not ResourceLoader.exists(args[0]):
		printerr("launch.gd: name the script to run after --, got %s" % [args])
		quit(1)
		return
	var script: Script = load(args[0])
	if script == null:
		quit(1)
		return
	# Deferred, so this script's own function has returned before its instance is replaced.
	call_deferred(&"set_script", script)
	call_deferred(&"_initialize")
