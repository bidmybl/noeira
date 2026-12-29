class_name AppController
extends Node3D

enum Mode { AMBIENT_STANDALONE, IMMERSIVE, CREATOR }
signal mode_changed(mode: Mode)

const SPEED := 2.2
const WALK_KEYS := [KEY_W, KEY_A, KEY_S, KEY_D]
@export var world: WorldDescriptor
@onready var view: Camera3D = $View
@onready var controls: Control = $Overlay/Controls
var mode := Mode.AMBIENT_STANDALONE
var preset := 0
var sensitivity := 0.0025
var drift := false
var climate := EnvironmentController.new()
var host := preload("res://scripts/desktop/desktop_host.gd").new()
var objects := WorldObjects.new()
var creator := CreatorPanel.new()
var store := StateStore.new()
var defaults: Dictionary
var atmosphere := preload("res://scripts/world/atmosphere.gd").new()
var inactive := false
var quality := 1
var cap := 30
var save_timer := Timer.new()
var saving := false
var _phase := 0.0
var _held: Dictionary[int, bool] = {}
var _transition: Tween


func _ready() -> void:
    var room := world.entry_scene.instantiate() as Node3D
    add_child(room)
    climate.select(world.atmosphere)
    add_child(atmosphere)
    atmosphere.setup(climate, room)
    add_child(objects)
    objects.setup(room, climate, $Overlay)
    defaults = StateStore.snapshot(self)
    saving = not get_tree().has_meta("testing") and "--no-save" not in OS.get_cmdline_user_args()
    if get_tree().has_meta("test_store"):
        store = get_tree().get_meta("test_store")
    if saving:
        store.restore(self)
    add_child(save_timer)
    save_timer.one_shot = true
    save_timer.wait_time = 0.45
    save_timer.timeout.connect(flush)
    objects.registry.edited.connect(dirty)
    climate.settings_changed.connect(dirty.unbind(1))
    var style := preload("res://scripts/ui/world_theme.gd").new()
    controls.theme = style
    creator.theme = style
    mode_changed.connect(update_limit.unbind(1))
    get_window().min_size = Vector2i(850,640)
    update_limit()
    set_quality(quality)
    save_timer.stop()
    controls.setup(self)
    $Overlay.add_child(creator)
    creator.setup(self)
    _restore_view()


func _restore_view() -> void:
    _phase = 0.0
    view.transform = world.views[preset]


func select_view(index: int) -> bool:
    if mode != Mode.AMBIENT_STANDALONE or index < 0 or index >= world.views.size():
        return false
    preset = index
    dirty()
    if _transition:
        _transition.kill()
    _transition = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    _transition.tween_property(view, "transform", world.views[index], 0.85)
    _transition.finished.connect(_restore_view)
    return true


func switch_mode(next: Mode) -> bool:
    if next == mode or next not in Mode.values():
        return false
    if mode != Mode.IMMERSIVE and next != Mode.IMMERSIVE:
        return false
    if _transition:
        _transition.kill()
    _held.clear()
    objects.hint.hide()
    objects.reading = 0
    mode = next
    if mode != Mode.CREATOR:
        _restore_view()
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if mode == Mode.IMMERSIVE else Input.MOUSE_MODE_VISIBLE
    mode_changed.emit(mode)
    return true


func recover() -> void:
    if mode == Mode.CREATOR:
        _held.clear()
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
        mode = Mode.AMBIENT_STANDALONE
        _restore_view()
        mode_changed.emit(mode)
    else:
        switch_mode(Mode.AMBIENT_STANDALONE)


func _notification(what: int) -> void:
    # Modal dialogs temporarily take window focus while the application stays active.
    if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT and mode != Mode.IMMERSIVE:
        return
    if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT] and is_node_ready():
        set_inactive(true)
    elif what in [NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_WM_WINDOW_FOCUS_IN] and is_node_ready():
        set_inactive(false)


func dirty() -> void:
    if saving:
        save_timer.start()


func flush() -> void:
    if saving and not store.write(StateStore.snapshot(self)):
        push_warning("Could not save world state")


func reset_world(confirmed: bool) -> void:
    if confirmed and saving and store.write(defaults):
        saving = false
        get_tree().reload_current_scene.call_deferred()


func _exit_tree() -> void:
    host.detach()
    OS.low_processor_usage_mode = false
    if saving and not save_timer.is_stopped():
        flush()
    _held.clear()
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _input(event: InputEvent) -> void:
    if event is InputEventKey and not event.echo:
        if mode == Mode.AMBIENT_STANDALONE and event.pressed:
            if event.physical_keycode == KEY_H:
                controls.show_panel(false)
                controls.visible = not controls.visible
                return
            if event.keycode == KEY_F1:
                controls.show()
        if event.pressed and event.keycode == KEY_F11:
            var win := get_window()
            win.mode = Window.MODE_WINDOWED if win.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
        if event.pressed and event.keycode == KEY_ESCAPE and get_window().mode == Window.MODE_FULLSCREEN:
            get_window().mode = Window.MODE_WINDOWED
        if event.pressed and event.keycode in [KEY_ESCAPE, KEY_F1]:
            if mode != Mode.AMBIENT_STANDALONE:
                recover()
                controls.show_panel(event.keycode == KEY_F1)
            else:
                controls.show_panel(event.keycode == KEY_F1 and not controls.panel_open())
            get_viewport().set_input_as_handled()
        elif mode == Mode.IMMERSIVE and event.pressed and event.physical_keycode == KEY_E:
            objects.interact(view)
        elif mode == Mode.IMMERSIVE and event.pressed and event.physical_keycode == KEY_C:
            switch_mode(Mode.CREATOR)
        elif mode == Mode.IMMERSIVE and event.physical_keycode in WALK_KEYS:
            _held[event.physical_keycode] = event.pressed
    elif mode == Mode.IMMERSIVE and event is InputEventMouseMotion:
        view.rotation.y -= event.screen_relative.x * sensitivity
        view.rotation.x = clampf(view.rotation.x - event.screen_relative.y * sensitivity, -1.4, 1.4)


func _physics_process(delta: float) -> void:
    if mode != Mode.IMMERSIVE:
        return
    var direction := Vector3(
        int(_held.get(KEY_D, false)) - int(_held.get(KEY_A, false)), 0,
        int(_held.get(KEY_S, false)) - int(_held.get(KEY_W, false)))
    var step := direction.normalized().rotated(Vector3.UP, view.rotation.y) * SPEED * delta
    view.position = world.walk(view.position, step)


func _process(delta: float) -> void:
    if mode == Mode.IMMERSIVE:
        objects.guide(view, delta)
    if mode != Mode.AMBIENT_STANDALONE or (_transition and _transition.is_running()):
        return
    if drift and not climate.reduced and not inactive:
        _phase += delta * 0.35
        view.transform = world.views[preset]
        view.rotation.y += sin(_phase) * 0.009
    elif _phase != 0.0:
        _restore_view()


func set_quality(level: int) -> void:
    quality = clampi(level,0,2)
    $Skylight.shadow_enabled = quality > 0
    objects.room.get_node("DeskLamp/Pool").shadow_enabled = quality > 0
    atmosphere.drops.multimesh.visible_instance_count = [400,1000,1800][quality]
    get_viewport().msaa_3d = Viewport.MSAA_2X if quality == 2 else Viewport.MSAA_DISABLED
    dirty()


func set_cap(value: int) -> void:
    cap = 15 if value == 15 else 30
    update_limit()
    dirty()


func update_limit() -> void:
    Engine.max_fps = 5 if inactive else (60 if mode == Mode.IMMERSIVE else cap)


func set_inactive(value: bool) -> void:
    inactive = value
    OS.low_processor_usage_mode = inactive
    if inactive:
        recover()
    atmosphere.set_process(not inactive)
    update_limit()
