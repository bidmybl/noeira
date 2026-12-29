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
            await test_runtime(current_scene as AppController)
            return
        push_error("Missing floor geometry")
    quit(1)


var failures := 0
var checks := 0


func check(ok: bool, message: String) -> void:
    checks += 1
    if not ok:
        failures += 1
        push_error(message)


func key(code: Key, pressed := true) -> void:
    var event := InputEventKey.new()
    event.keycode = code
    event.physical_keycode = code
    event.pressed = pressed
    root.push_input(event)


func snapshot(label: String) -> void:
    if "--capture" in OS.get_cmdline_user_args():
        await RenderingServer.frame_post_draw
        var image := root.get_texture().get_image()
        check(image.save_png("user://" + label + ".png") == OK, "Screenshot failed")


func test_runtime(app: AppController) -> void:
    var room := app.get_node("HorizonApartment")
    var world := app.world
    var ambient := AppController.Mode.AMBIENT_STANDALONE
    var immersive := AppController.Mode.IMMERSIVE
    var creator := AppController.Mode.CREATOR
    var graphical := DisplayServer.get_name() != "headless"
    check(app.mode == ambient and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "Unsafe startup")
    app.controls.hide()
    await snapshot("room")
    var city := room.get_node("Skyline") as MultiMeshInstance3D
    check(city.multimesh.instance_count > 100 and city.multimesh.instance_count < 900, "City budget")
    var pieces := room.find_children("*", "MeshInstance3D", true, false)
    check(pieces.size() < 500, "Interior mesh budget")
    print("Interior meshes: ", pieces.size(), ", city instances: ", city.multimesh.instance_count)
    var near_point := room.get_node("Monitor").global_position as Vector3
    var far_point := room.get_node("NearRoof").global_position as Vector3
    var near_start := app.view.unproject_position(near_point)
    var far_start := app.view.unproject_position(far_point)
    var entrance := app.view.position
    app.view.position = world.walk(entrance, Vector3.LEFT * 0.4)
    var near_shift := near_start.distance_to(app.view.unproject_position(near_point))
    var far_shift := far_start.distance_to(app.view.unproject_position(far_point))
    check(near_shift > far_shift * 10, "Parallax missing")
    app.view.position = world.walk(app.view.position, Vector3.FORWARD * 4.5)
    check(app.view.position.z < -1.7, "Blocked central aisle")
    await snapshot("window")
    app.view.position = entrance
    check(not app.switch_mode(creator), "Invalid transition accepted")
    check(not app.select_view(-1) and not app.select_view(2), "Invalid preset accepted")
    check(app.select_view(1), "Desk unavailable")
    await create_timer(1.0).timeout
    check(app.view.transform.is_equal_approx(world.views[1]), "Transition failed")
    check(app.view.is_position_in_frustum(room.get_node("Monitor").global_position), "Desk framing")
    await snapshot("desk")
    app.controls.show()
    app.drift = true
    app._process(0.5)
    check(not app.view.transform.is_equal_approx(world.views[1]), "No drift")
    app.drift = false
    app._process(0.1)
    check(app.view.transform.is_equal_approx(world.views[1]), "Drift persisted")
    check(app.select_view(0), "Room unavailable")
    await create_timer(1.0).timeout
    key(KEY_F1)
    key(KEY_F1, false)
    check(app.controls.panel_open(), "F1 failed")
    await snapshot("panel")
    key(KEY_ENTER)
    key(KEY_ENTER, false)
    check(app.mode == immersive and not app.controls.visible, "Explore failed")
    if graphical:
        check(Input.mouse_mode == Input.MOUSE_MODE_CAPTURED, "Mouse not captured")
    check(not app.select_view(1), "Preset during walk")
    var start := app.view.position
    key(KEY_W)
    app._physics_process(0.25)
    check(is_equal_approx(start.distance_to(app.view.position), 0.55), "Walk speed")
    var motion := InputEventMouseMotion.new()
    motion.screen_relative = Vector2(50, 1000)
    motion.relative = motion.screen_relative
    root.push_input(motion)
    check(app.view.rotation.y < 0.2 and is_equal_approx(app.view.rotation.x, -1.4), "Look limits")
    key(KEY_ESCAPE)
    check(app.mode == ambient and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "Escape failed")
    check(app.switch_mode(immersive), "Reentry failed")
    app._physics_process(0.25)
    check(app.view.position.is_equal_approx(start), "Held key leaked")
    key(KEY_A)
    app.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
    check(app.mode == ambient and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "Focus loss")
    check(app.switch_mode(immersive) and app.switch_mode(creator), "Creator transition")
    check(Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "Creator captured pointer")
    check(app.switch_mode(immersive), "Creator exit")
    app._physics_process(0.25)
    check(app.view.position.is_equal_approx(start), "Focus leaked input")
    key(KEY_F1)
    check(app.mode == ambient and app.controls.panel_open(), "F1 recovery")
    check(room == app.get_node("HorizonApartment"), "World replaced")
    check(app.find_children("*", "Camera3D", true, false).size() == 1, "Duplicate camera")
    check(root.get_camera_3d() == app.view, "Lost active camera")
    var forward := Vector3.FORWARD * 20
    check(is_equal_approx(world.walk(Vector3(-1, 1.6, 2), forward).z, 1.23), "Desk collision")
    check(is_equal_approx(world.walk(Vector3(1.65, 1.6, 2), forward).z, 0.165), "Coffee table")
    check(is_equal_approx(world.walk(Vector3(-2, 1.6, 2), forward).z, 1.78), "Chair collision")
    check(is_equal_approx(world.walk(Vector3(2.6, 1.6, 0), forward).z, -0.99), "Sofa collision")
    check(is_equal_approx(world.walk(Vector3.ZERO, forward).z, -2.67), "Window bound")
    check(is_equal_approx(world.walk(Vector3.ZERO, -forward).z, 2.72), "Rear bound")
    check(is_equal_approx(world.walk(Vector3(0, 0, 2), Vector3.RIGHT * 20).x, 3.67), "Wall bound")
    print("Runtime checks: ", checks, ", failures: ", failures)
    if not failures:
        print("PASS: main scene initialized")
    quit(1 if failures else 0)
