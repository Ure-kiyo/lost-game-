class_name NodeScan
extends Object
## Walks the imported glTF tree. The Blender scene keeps dozens of nested
## nodes with names that vary between exports, so a flat recursive scan beats
## guessing exact paths.

static func find(root: Node, partial: String) -> Node3D:
	for n in all(root):
		if n is Node3D and str(n.name).contains(partial):
			return n
	return null

## Returns the first node whose name contains every entry in parts.
static func find_any(root: Node, parts: Array) -> Node3D:
	for n in all(root):
		if n is Node3D and _matches(n, parts):
			return n
	return null

static func all(root: Node) -> Array[Node]:
	var out: Array[Node] = []
	_collect(root, out)
	return out

static func names(root: Node) -> void:
	print("LOST: 3D nodes under ", root.name)
	for n in all(root):
		if n is Node3D:
			print("  ", n.name, " (", n.get_class(), ")")


static func _matches(n: Node, parts: Array) -> bool:
	for p in parts:
		if not str(n.name).contains(str(p)):
			return false
	return true


static func _collect(n: Node, out: Array[Node]) -> void:
	out.append(n)
	for c in n.get_children():
		_collect(c, out)
