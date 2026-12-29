extends SceneTree


func _initialize() -> void:
    set_meta("testing", true)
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
    key(KEY_H)
    check(not app.controls.visible, "Hide controls")
    await snapshot("room")
    await test_climate(app, room)
    await test_audio(app)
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
    check(app.controls.panel.get_global_rect().end.y <= 720, "Controls exceed 720p")
    await snapshot("panel")
    if graphical and "--capture" in OS.get_cmdline_user_args():
        var original := root.size
        root.size = Vector2i(1280,720)
        await process_frame
        await snapshot("small")
        check(root.size == Vector2i(1280,720) and app.controls.panel.get_global_rect().end.y < 720, "Resize")
        var settings := app.controls.find_children("*","Button",true,false)
        for item in settings:
            if item.text == "Settings":
                item.pressed.emit()
        await snapshot("settings")
        root.size = original
        await process_frame
        app.controls.explore.grab_focus()
    key(KEY_ENTER)
    key(KEY_ENTER, false)
    check(app.mode == immersive and not app.controls.visible, "Explore failed")
    check(Engine.max_fps == 60, "Explore cap")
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
    check(app.inactive and OS.low_processor_usage_mode and Engine.max_fps == 5 and not app.atmosphere.is_processing(), "Inactive power")
    app.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
    check(not OS.low_processor_usage_mode and Engine.max_fps == 30 and app.atmosphere.is_processing(), "Restore power")
    app.set_quality(0)
    check(not app.get_node("Skylight").shadow_enabled and app.atmosphere.drops.multimesh.visible_instance_count == 400, "Low quality")
    app.set_quality(2)
    check(app.get_viewport().msaa_3d == Viewport.MSAA_2X, "High quality")
    app.set_quality(1)
    app.set_cap(15)
    check(Engine.max_fps == 15, "Low cap")
    app.set_cap(30)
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
    await test_objects(app)
    test_host(app.host)
    print("Runtime checks: ", checks, ", failures: ", failures)
    if not failures:
        print("PASS: main scene initialized")
    quit(1 if failures else 0)


func test_climate(app: AppController, room: Node3D) -> void:
    var fake := [23.99]
    var model := EnvironmentController.new(func(): return fake[0])
    model.set_manual(-1)
    check(model.target == 0.0, "Lower bound")
    model.set_manual(25)
    check(model.target == 23.99, "Upper bound")
    model.set_manual(NAN)
    check(model.target == 23.99, "Nonfinite clock")
    model.set_local(true)
    model.advance(5.0)
    fake[0] = 24.01
    model.advance(0.95)
    model.advance(0.06)
    check(model.hour > 23.99 and model.hour < 24, "Midnight arc")
    model.advance(4.0)
    check(is_equal_approx(model.hour, 0.01), "Clock wrap")
    model.set_paused(true)
    fake[0] = 13.0
    model.set_rain(true)
    model.advance(4.0)
    check(is_equal_approx(model.hour, 0.01) and model.wetness == 0, "Pause")
    model.set_paused(false)
    model.advance(0.25)
    check(model.target == 13 and model.wetness == 0.25, "Resume")
    model.set_local(false)
    var frozen := model.target
    model.advance(5.0)
    check(model.hour == frozen and not model.local, "Manual clock")
    model.select(&"night")
    model.advance(0.1)
    check(model.hour != frozen and model.hour != 23.0, "Time easing")
    model.set_paused(true)
    var partial := model.hour
    model.advance(1.0)
    check(model.hour == partial, "Transition pause")

    var state := app.climate
    var sun := app.get_node("Skylight") as DirectionalLight3D
    var drops := room.get_node("ExteriorRain") as MultiMeshInstance3D
    var lamp := room.get_node("DeskLamp/Pool") as OmniLight3D
    var energy := sun.light_energy
    state.select(&"dawn")
    state.advance(5)
    check(state.hour == 6 and sun.light_energy > energy, "Dawn lighting")
    await snapshot("dawn")
    state.select(&"night")
    state.advance(5)
    check(state.hour == 23 and sun.light_energy < energy, "Night lighting")
    await snapshot("night")
    state.select(&"blue_hour")
    state.advance(5)
    check(state.hour == 19 and is_equal_approx(sun.light_energy, energy), "Blue Hour")
    state.set_rain(true)
    state.advance(2)
    check(drops.visible and drops.multimesh.instance_count == 1800, "Bounded rain")
    check(drops.custom_aabb.end.z < -3 and sun.light_energy < energy, "Exterior storm")
    await snapshot("rain")
    state.set_lights(false)
    check(not lamp.visible and not room.get_node("ShelfLight").visible, "Interior lighting")
    state.set_lights(true)
    state.set_reduced(true)
    app.drift = true
    app._process(0.3)
    check(not drops.visible and app.view.transform.is_equal_approx(app.world.views[0]), "Reduced motion")
    app.drift = false
    state.set_reduced(false)
    check(drops.visible and lamp.visible, "Restore weather and lights")
    app.switch_mode(AppController.Mode.IMMERSIVE)
    app.recover()
    check(state.raining and state.hour == 19, "Mode lost climate")
    app.controls.hide()
    state.set_rain(false)
    state.advance(2)
    check(not drops.visible and state.wetness == 0, "Clear weather")


func test_objects(app: AppController) -> void:
    var reg := app.objects.registry
    var room := app.objects.room
    var state := StateStore.new("user://test_%s.json" % Time.get_ticks_usec())
    check(StateStore.valid(app.defaults), "Invalid defaults")
    check(not reg.dispatch("desk", "ToggleDisplay"), "Wrong action")
    check(not reg.dispatch("unknown", "ToggleLight"), "Unknown ID")
    app.switch_mode(AppController.Mode.IMMERSIVE)
    app.view.position = Vector3(-1.3,1.58,1.64)
    app.view.look_at(Vector3(-1.12,1.04,0.46))
    app.objects.guide(app.view, 0)
    check(app.objects.hint.visible, "Missing action")
    await snapshot("interact")
    key(KEY_E)
    key(KEY_E, false)
    check(not room.get_node("DeskLamp/Pool").visible, "Lamp interaction")
    check(reg.dispatch("screen","ToggleDisplay") and not room.get_node("Display").visible, "Screen")
    check(reg.dispatch("shade","ToggleBlind") and room.get_node("Blind").visible, "Blind")
    check(reg.dispatch("time","ShowWorldTime") and app.objects.clock_text() == "19:00", "Clock")
    reg.dispatch("shade","ToggleBlind")
    key(KEY_C)
    key(KEY_C, false)
    var panel := app.creator
    check(panel.visible, "Creator missing")
    panel.create("Lamp")
    var entry := panel.draft.duplicate()
    panel.rotate_item(1)
    panel.tint()
    panel.commit()
    check(reg.items.size() == 1 and reg.items[entry.id].turn == 1, "Lamp create/rotate")
    check(not reg.put(entry), "Duplicate")
    entry.id = "prop_other"
    check(not reg.put(entry), "Overlap")
    entry.x = 5
    check(not reg.put(entry), "Bounds")
    entry.x = -2.72
    entry.kind = "Script"
    check(not reg.put(entry), "Unknown kind")
    entry.kind = "Clock"
    check(not reg.put(entry), "Incompatible binding")
    panel.select(1)
    var move := InputEventMouseButton.new()
    move.button_index = MOUSE_BUTTON_LEFT
    move.pressed = true
    move.position = app.view.unproject_position(Vector3(-2.7, ObjectRegistry.HEIGHT, -2.23))
    root.push_input(move)
    move.pressed = false
    root.push_input(move)
    panel.commit()
    check(is_equal_approx(reg.items.prop_1.x,-2.7), "Move")
    panel.create("Clock")
    panel.commit()
    panel.create("Decor")
    panel.commit()
    check(reg.dispatch("prop_3","SetTint") and reg.items.prop_3.color == 1, "Decor")
    panel.select(2)
    panel.binding.button_pressed = false
    check(panel.draft.action.is_empty(), "Unbind clock")
    panel.binding.button_pressed = true
    check(panel.draft.action == "ShowWorldTime", "Bind clock")
    await snapshot("creator")
    panel.clear_draft()
    var saved := StateStore.snapshot(app)
    for field in ["world","items","cap","quality","sensitivity","preset","hour","lamp"]:
        var invalid := saved.duplicate(true)
        invalid[field] = {"untrusted": "res://scripts/core/app_controller.gd"}
        check(not StateStore.valid(invalid), "Rejected malformed " + field)
    var malicious := saved.duplicate(true)
    malicious.items[0].action = "res://scripts/core/app_controller.gd"
    check(not StateStore.valid(malicious), "Rejected script path")
    check(state.write(saved), "Initial save")
    panel.select(1)
    panel.ask_delete()
    check(panel.confirm.visible and reg.items.size() == 3, "Delete confirmation")
    panel.confirm.hide()
    panel.confirm.confirmed.emit()
    check(reg.items.size() == 2 and not reg.remove("prop_1"), "Delete")
    check(state.write(StateStore.snapshot(app)), "Backup write")
    var file := FileAccess.open(state.path, FileAccess.WRITE)
    file.store_string("{corrupt")
    file.close()
    check(state.read().items.size() == 3, "Corrupt backup recovery")
    saved.schema = 99
    check(not StateStore.valid(saved), "Future schema")
    file = FileAccess.open(state.path, FileAccess.WRITE)
    file.store_string(JSON.stringify(saved))
    file.close()
    check(state.read().items.size() == 3, "Unknown schema backup")
    app.recover()
    state.restore(app)
    check(reg.items.size() == 3 and not reg.monitor and not reg.lamp, "Object restoration")
    check(app.mode == AppController.Mode.AMBIENT_STANDALONE and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "Unsafe restore")
    app.reset_world(false)
    check(reg.items.size() == 3, "Reset without confirmation")
    for suffix in ["", ".bak"]:
        DirAccess.remove_absolute(state.path + suffix)


func test_audio(app: AppController) -> void:
    var fx := app.atmosphere.features
    var twin := preload("res://scripts/audio/audio_feature_source.gd").new()
    check(fx.sample(0.2,false) == 0 and not fx.valid, "Audio default")
    fx.enable_test(true)
    twin.enable_test(true)
    check(fx.sample(0.1,false) == twin.sample(0.1,false) and fx.valid, "Determinism")
    twin.intensity = 4
    check(twin.smooth(Vector3(5,2,9),9,true) <= 0.18001 and twin.bands == Vector3.ONE, "Clamp")
    check(twin.smooth(Vector3(-2,-3,-1),9,true) == 0, "Negative bands")
    twin.smooth(Vector3.ONE,0.5,true)
    check(twin.smooth(Vector3(NAN,0,0),5,true) == 0 and not twin.valid, "Disconnect")
    fx.intensity = 1
    app.atmosphere._process(0.5)
    var gain: float = app.atmosphere.city.get_shader_parameter("reaction")
    check(gain > 0 and gain <= 0.18, "Emission response")
    await snapshot("reactive")
    check(fx.sample(5,true) == 0 and not fx.valid, "Reduced motion signal")
    fx.sample(0.2,false)
    fx.enable_test(false)
    app.atmosphere._process(5)
    check(app.atmosphere.city.get_shader_parameter("reaction") == 0 and not fx.valid, "Signal decay")


class FakeHost extends "res://scripts/desktop/desktop_host.gd":
    var fail := false
    var releases := 0

    func capabilities() -> Dictionary:
        return {"native": true}

    func _attach() -> Error:
        return FAILED if fail else OK

    func _detach() -> void:
        releases += 1


func test_host(host: RefCounted) -> void:
    check(not host.capabilities().native and host.attach(true) == ERR_UNAVAILABLE, "Standalone capability")
    check(host.status == host.Status.STANDALONE, "Unsafe fallback")
    var fake := FakeHost.new()
    check(fake.attach(false) == ERR_UNAUTHORIZED, "Missing opt-in")
    fake.fail = true
    check(fake.attach(true) == FAILED and fake.releases == 1, "Failed attach cleanup")
    fake.fail = false
    check(fake.attach(true) == OK and fake.status == fake.Status.ATTACHED, "Mock attach")
    fake.detach()
    fake.detach()
    check(fake.releases == 2 and fake.status == fake.Status.STANDALONE, "Mock detach")
