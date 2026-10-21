extends Node

var camera: Camera3D = null
var active_scene_tree: SceneTree = null

func get_camera() -> Camera3D:
	if !camera:
		push_error("Game camera is uninitialized")
	return camera

func get_scene_tree() -> SceneTree:
	if !active_scene_tree:
		push_error("Game active_scene_tree is uninitialized")
	return active_scene_tree
