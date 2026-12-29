extends SceneTree


func _initialize() -> void:
    run.call_deferred()


func run() -> void:
    var args := OS.get_cmdline_user_args()
    if args.size() != 2 or not args[1].is_valid_identifier():
        quit(1)
        return
    var store := StateStore.new("user://restart_" + args[1] + ".json")
    set_meta("test_store", store)
    if change_scene_to_file("res://scenes/app/main.tscn") != OK:
        quit(1)
        return
    await scene_changed
    var app := current_scene as AppController
    var reg := app.objects.registry
    if args[0] == "write":
        app.select_view(1)
        app.climate.select(&"night")
        app.climate.set_rain(true)
        app.sensitivity = 0.003
        app.set_cap(15)
        app.set_quality(0)
        reg.dispatch("shade","ToggleBlind")
        reg.put(ObjectRegistry.make("prop_1", "Clock", Vector2(-1.6,-2.23)))
        app.switch_mode(AppController.Mode.IMMERSIVE)
        # Exit while the debounce timer is pending.
    else:
        if not (app.preset == 1 and app.climate.hour == 23 and app.climate.raining
                and app.cap == 15 and app.quality == 0 and reg.blind and reg.items.has("prop_1") and app.sensitivity == 0.003
                and app.mode == AppController.Mode.AMBIENT_STANDALONE):
            push_error("Restart did not restore expected safe state")
            quit(1)
            return
        app.reset_world(true)
        await scene_changed
        app = current_scene
        if not app.objects.registry.items.is_empty() or app.preset != 0:
            quit(1)
            return
        for suffix in ["", ".bak"]:
            DirAccess.remove_absolute(store.path + suffix)
    print("PASS: restart ", args[0])
    quit()
