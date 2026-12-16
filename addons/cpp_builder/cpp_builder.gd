@tool
extends EditorPlugin

var build_button: Button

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
	build_button.disabled = true
	build_button.text = "Compiling..."
	print("--- Starting SCons C++ Build ---")
	
	# Resolve the parent directory where SConstruct lives
	var project_dir := ProjectSettings.globalize_path("res://")
	var root_dir := project_dir.path_join("..").simplify_path()
	
	# Run python -m SCons in the root folder
	var output := []
	var args := ["-c", "cd /d \"%s\" && python -m SCons dev_build=yes" % root_dir]
	var exit_code := OS.execute("cmd.exe", args, output, true)
	
	for line in output:
		print(line)
		
	if exit_code == 0:
		print("C++ build complete! ---")
	else:
		push_error("--- C++ build failure (Exit Code: %d)" % exit_code)
		
	build_button.text = "Compile C++"
	build_button.disabled = false
