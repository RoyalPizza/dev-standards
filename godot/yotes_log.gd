class_name YotesLog
## Project logger. All logging, warnings, and errors go through here.
##
## debug/info only print in debug builds. warn/error always log.
## Optional [param category] adds a [Category] prefix.
## Optional [param node] appends the node's path.


static func debug(message: String, category: String = "", node: Node = null) -> void:
	if not OS.is_debug_build():
		return

	print("[DEBUG] ", _format(message, category, node))


static func info(message: String, category: String = "", node: Node = null) -> void:
	if not OS.is_debug_build():
		return

	print("[INFO] ", _format(message, category, node))


# TODO: Decide later. push_warning/push_error may report this file's line instead of the caller's.
# Options: add caller file:line via get_stack(), call push_warning/push_error directly instead of
# YotesLog, or drop YotesLog entirely.
static func warn(message: String, category: String = "", node: Node = null) -> void:
	push_warning(_format(message, category, node))


static func error(message: String, category: String = "", node: Node = null) -> void:
	push_error(_format(message, category, node))


static func not_implemented() -> void:
	var stack := get_stack()
	if stack.size() < 2:
		warn("Not implemented")
		return

	var caller: Dictionary = stack[1]
	warn("Not implemented: %s (%s:%d)" % [caller["function"], caller["source"], caller["line"]])


static func _format(message: String, category: String, node: Node) -> String:
	var text := message
	if not category.is_empty():
		text = "[%s] %s" % [category, text]

	if is_instance_valid(node):
		var node_path: String = str(node.get_path()) if node.is_inside_tree() else str(node.name)
		text = "%s (%s)" % [text, node_path]

	return text
