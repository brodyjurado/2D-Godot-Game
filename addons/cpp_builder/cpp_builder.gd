@tool
extends EditorPlugin

var build_button: Button
var is_building: bool = false

func _enter_tree() -> void:
	build_button = Button.new()
	build_button.text = "Compile C++"
	build_button.pressed.connect(_on_build_pressed)
	add_control_to_container(CONTAINER_TOOLBAR, build_button)

func _exit_tree() -> void:
	if build_button:
		remove_control_from_container(CONTAINER_TOOLBAR, build_button)
		build_button.queue_free()

func _on_build_pressed() -> void:
	if is_building:
		return
	
	is_building = true
	build_button.disabled = true
	build_button.text = "Compiling..."
	print("Starting SCons C++ build...")
	
	var root_dir := ProjectSettings.globalize_path("res://")
	
	# Run on a background thread so the editor stays responsive
	WorkerThreadPool.add_task(_run_scons_task.bind(root_dir))

func _run_scons_task(root_dir: String) -> void:
	var output := []
	# Use /c (not -c) so cmd.exe executes and closes immediately
	var args := ["/c", "cd /d \"%s\" && python -m SCons dev_build=yes" % root_dir]
	var exit_code := OS.execute("cmd.exe", args, output, true)
	
	# Return to the main thread to print logs and re-enable the button
	call_deferred("_on_build_finished", exit_code, output)

func _on_build_finished(exit_code: int, output: Array) -> void:
	for line in output:
		print(line)
		
	if exit_code == 0:
		print("C++ build success!")
	else:
		push_error("C++ build failed (Exit Code: %d)" % exit_code)
		
	build_button.text = "Compile C++"
	build_button.disabled = false
	is_building = false
