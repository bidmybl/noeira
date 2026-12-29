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
var _phase := 0.0
var _held: Dictionary[int, bool] = {}
var _transition: Tween


func _ready() -> void:
    var room := world.entry_scene.instantiate() as Node3D
    add_child(room)
    climate.select(world.atmosphere)
    var atmosphere := preload("res://scripts/world/atmosphere.gd").new()
    add_child(atmosphere)
    atmosphere.setup(climate, room)
    controls.setup(self)
    _restore_view()


func _restore_view() -> void:
    _phase = 0.0
    view.transform = world.views[preset]


func select_view(index: int) -> bool:
    if mode != Mode.AMBIENT_STANDALONE or index < 0 or index >= world.views.size():
        return false
    preset = index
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
    if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT] and is_node_ready():
        recover()


func _exit_tree() -> void:
    _held.clear()
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _input(event: InputEvent) -> void:
    if event is InputEventKey and not event.echo:
        if event.pressed and event.keycode in [KEY_ESCAPE, KEY_F1]:
            if mode != Mode.AMBIENT_STANDALONE:
                recover()
                controls.show_panel(event.keycode == KEY_F1)
            else:
                controls.show_panel(event.keycode == KEY_F1 and not controls.panel_open())
            get_viewport().set_input_as_handled()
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
    if mode != Mode.AMBIENT_STANDALONE or (_transition and _transition.is_running()):
        return
    if drift and not climate.reduced:
        _phase += delta * 0.35
        view.transform = world.views[preset]
        view.rotation.y += sin(_phase) * 0.009
    elif _phase != 0.0:
        _restore_view()
