extends SceneTree

const SECONDS := 60
var app: AppController


func _initialize() -> void:
    set_meta("testing", true)
    run.call_deferred()


func run() -> void:
    if DisplayServer.get_name() == "headless":
        push_error("A graphical renderer is required")
        quit(1)
        return
    if change_scene_to_file("res://scenes/app/main.tscn") != OK:
        quit(1)
        return
    await scene_changed
    app = current_scene
    print("Display ", root.size, " ", RenderingServer.get_video_adapter_name())
    if "--inactive-only" not in OS.get_cmdline_user_args():
        await measure("low", 0, 15, false)
        await measure("medium", 1, 30, true)
        await measure("high", 2, 30, true)
        app.switch_mode(AppController.Mode.IMMERSIVE)
        await measure("explore", 1, 30, false)
    app.set_quality(1)
    app.climate.set_rain(true)
    app.climate.advance(2)
    for i in 4:
        await RenderingServer.frame_post_draw
    app.set_inactive(true)
    var started := Time.get_ticks_usec()
    var draws := Engine.get_frames_drawn()
    while Time.get_ticks_usec() - started < SECONDS * 1000000:
        await process_frame
    print("inactive cap=%d seconds=%.2f redraws=%d" % [Engine.max_fps,
        (Time.get_ticks_usec()-started)/1000000.0, Engine.get_frames_drawn()-draws])
    app.set_inactive(false)
    await RenderingServer.frame_post_draw
    print("PASS: timed samples complete")
    quit()


func measure(label: String, quality: int, cap: int, rain: bool) -> void:
    app.set_quality(quality)
    app.set_cap(cap)
    app.climate.set_rain(rain)
    app.climate.advance(2)
    for i in 4:
        await RenderingServer.frame_post_draw
    var started := Time.get_ticks_usec()
    var last := started
    var times: Array[float] = []
    var memory := OS.get_static_memory_usage()
    while last - started < SECONDS * 1000000:
        await RenderingServer.frame_post_draw
        var now := Time.get_ticks_usec()
        times.append((now-last)/1000.0)
        last = now
    times.sort()
    print("%s cap=%d frames=%d seconds=%.2f fps=%.2f p95_ms=%.2f memory=%d..%d" % [
        label, Engine.max_fps, times.size(), (last-started)/1000000.0,
        times.size()*1000000.0/(last-started), times[floori(times.size()*0.95)],
        memory, OS.get_static_memory_usage()])
