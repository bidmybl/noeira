extends VBoxContainer

const LABELS := {
    "reset": "Reset world", "creator": "Creator",
    "open": "Controls   F1", "enter": "Explore   ·   WASD + mouse   ·   Esc to return",
    "room": "Room", "desk": "Desk", "drift": "Camera drift",
    "speed": "Mouse sensitivity", "exit": "Quit",
    "dawn": "Dawn", "blue_hour": "Blue Hour", "night": "Night",
    "clock": "Local time", "pause": "Pause", "rain": "Rain",
    "lights": "Interior lights", "reduce": "Reduce motion", "time": "Time   %02d:%02d",
}
var panel := PanelContainer.new()
var explore: Button


func button(parent: Control, key: String, action: Callable) -> Button:
    var item := Button.new()
    item.text = LABELS[key]
    item.pressed.connect(action)
    parent.add_child(item)
    return item


func setup(app: AppController) -> void:
    button(self, "open", func(): show_panel(not panel.visible))
    add_child(panel)
    var style := StyleBoxFlat.new()
    style.bg_color = Color("191b28ef")
    style.set_corner_radius_all(8)
    style.set_content_margin_all(14)
    panel.add_theme_stylebox_override("panel", style)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 8)
    panel.add_child(column)
    var title := Label.new()
    title.text = app.world.display_name
    column.add_child(title)
    var row := HBoxContainer.new()
    column.add_child(row)
    for index in 2:
        var choice := button(row, ["room", "desk"][index], app.select_view.bind(index))
        choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    add_climate(column, app.climate)
    var drift := CheckButton.new()
    drift.text = LABELS.drift
    drift.button_pressed = app.drift
    drift.toggled.connect(func(enabled: bool): app.drift = enabled)
    drift.disabled = app.climate.reduced
    drift.toggled.connect(app.dirty.unbind(1))
    column.add_child(drift)
    app.climate.settings_changed.connect(func(model: EnvironmentController): drift.disabled = model.reduced)
    var label := Label.new()
    label.text = LABELS.speed
    column.add_child(label)
    var speed := HSlider.new()
    speed.min_value = 1
    speed.max_value = 10
    speed.value = app.sensitivity * 2000
    speed.value_changed.connect(func(value: float): app.sensitivity = value / 2000)
    speed.value_changed.connect(app.dirty.unbind(1))
    column.add_child(speed)
    explore = button(column, "enter", app.switch_mode.bind(AppController.Mode.IMMERSIVE))
    button(column, "creator", func():
        app.switch_mode(AppController.Mode.IMMERSIVE)
        app.switch_mode(AppController.Mode.CREATOR))
    var confirm := ConfirmationDialog.new()
    confirm.dialog_text = "Reset the apartment and remove all placed objects?"
    confirm.confirmed.connect(app.reset_world.bind(true))
    add_child(confirm)
    var actions := HBoxContainer.new()
    column.add_child(actions)
    button(actions, "reset", confirm.popup_centered)
    button(actions, "exit", get_tree().quit).size_flags_horizontal = Control.SIZE_EXPAND_FILL
    app.mode_changed.connect(func(mode: AppController.Mode):
        show_panel(false)
        visible = mode == AppController.Mode.AMBIENT_STANDALONE)
    show_panel(false)


func panel_open() -> bool:
    return panel.visible


func show_panel(open: bool) -> void:
    panel.visible = open
    if open:
        explore.grab_focus()
    else:
        get_viewport().gui_release_focus()


func toggle(parent: Control, key: String, action: Callable) -> CheckButton:
    var item := CheckButton.new()
    item.text = LABELS[key]
    item.toggled.connect(action)
    item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    parent.add_child(item)
    return item


func add_climate(column: Control, state: EnvironmentController) -> void:
    var presets := HBoxContainer.new()
    column.add_child(presets)
    for id in EnvironmentController.PRESETS:
        var choice := button(presets, id, state.select.bind(id))
        choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var time := Label.new()
    column.add_child(time)
    var slider := HSlider.new()
    slider.max_value = 23.99
    slider.step = 0.01
    slider.value_changed.connect(state.set_manual)
    column.add_child(slider)
    var clock_row := HBoxContainer.new()
    column.add_child(clock_row)
    var clock := toggle(clock_row, "clock", state.set_local)
    var pause := toggle(clock_row, "pause", state.set_paused)
    var weather := HBoxContainer.new()
    column.add_child(weather)
    var rain := toggle(weather, "rain", state.set_rain)
    var lights := toggle(weather, "lights", state.set_lights)
    var reduce := toggle(column, "reduce", state.set_reduced)
    var sync := func(model: EnvironmentController):
        var minutes := floori(model.target * 60.0 + 0.00001)
        time.text = LABELS.time % [minutes / 60, minutes % 60]
        slider.set_value_no_signal(model.target)
        slider.editable = not model.local
        clock.set_pressed_no_signal(model.local)
        pause.set_pressed_no_signal(model.paused)
        rain.set_pressed_no_signal(model.raining)
        lights.set_pressed_no_signal(model.lights)
        reduce.set_pressed_no_signal(model.reduced)
    state.settings_changed.connect(sync)
    state.clock_sampled.connect(sync)
    sync.call(state)
