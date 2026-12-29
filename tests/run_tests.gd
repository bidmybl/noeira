extends SceneTree


func _initialize() -> void:
    run.call_deferred()


func run() -> void:
    var path: String = ProjectSettings.get_setting("application/run/main_scene", "")
    if change_scene_to_file(path) != OK:
        push_error("Cannot start main scene: " + path)
        quit(1)
        return
    await scene_changed
    var room := current_scene.get_node_or_null("HorizonApartment") as Node3D
    var camera := current_scene.get_node_or_null("View") as Camera3D
    var light := current_scene.get_node_or_null("Skylight") as DirectionalLight3D
    if not current_scene is Node3D or not current_scene.is_node_ready() or not room:
        push_error("Apartment failed to initialize")
    elif not camera or root.get_camera_3d() != camera:
        push_error("Expected active View camera")
    elif not light or not light.is_visible_in_tree() or light.light_energy <= 0:
        push_error("Missing skylight")
    else:
        var floor_mesh := room.get_node_or_null("Floor") as MeshInstance3D
        if floor_mesh and floor_mesh.mesh and floor_mesh.is_visible_in_tree():
            print("PASS: main scene initialized")
            quit(0)
            return
        push_error("Missing floor geometry")
    quit(1)
