class_name EnvironmentController
extends RefCounted

signal changed
signal clock_sampled(state: EnvironmentController)
signal settings_changed(state: EnvironmentController)

const PRESETS := {&"dawn": 6.0, &"blue_hour": 19.0, &"night": 23.0}
var hour: float = PRESETS.blue_hour
var target := hour
var local := false
var paused := false
var raining := false
var reduced := false
var lights := true
var wetness := 0.0
var _clock: Callable
var _poll := 0.0


func _init(clock := Callable()) -> void:
    _clock = clock if clock.is_valid() else local_hour


static func local_hour() -> float:
    var now := Time.get_time_dict_from_system()
    return now.hour + now.minute / 60.0 + now.second / 3600.0


func set_manual(value: float) -> void:
    if not is_finite(value):
        return
    local = false
    target = clampf(value, 0.0, 23.99)
    settings_changed.emit(self)


func select(id: StringName) -> void:
    if PRESETS.has(id):
        set_manual(PRESETS[id])


func set_local(enabled: bool) -> void:
    local = enabled
    if local:
        _sample()
    else:
        target = minf(hour, 23.99)
    settings_changed.emit(self)


func _sample() -> void:
    var value: float = _clock.call()
    if is_finite(value):
        target = fposmod(value, 24.0)
    _poll = 1.0


func set_paused(enabled: bool) -> void:
    paused = enabled
    if local and not paused:
        _sample()
    settings_changed.emit(self)


func set_rain(enabled: bool) -> void:
    raining = enabled
    settings_changed.emit(self)


func set_reduced(enabled: bool) -> void:
    reduced = enabled
    settings_changed.emit(self)
    changed.emit()


func set_lights(enabled: bool) -> void:
    lights = enabled
    settings_changed.emit(self)
    changed.emit()


func advance(delta: float) -> void:
    if paused or delta <= 0.0:
        return
    if local:
        _poll -= delta
        if _poll <= 0.0:
            _sample()
            clock_sampled.emit(self)
    var rain_target := float(raining)
    if hour == target and wetness == rain_target:
        return
    # Shortest arc, including 23:59 -> 00:00. Exponential easing is frame independent.
    var distance := wrapf(target - hour, -12.0, 12.0)
    var weight := 1.0 - exp(-3.8 * delta)
    hour = fposmod(hour + distance * weight, 24.0)
    if absf(distance) * (1.0 - weight) < 0.0001:
        hour = target
    wetness = move_toward(wetness, rain_target, delta)
    changed.emit()
