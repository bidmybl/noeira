extends VBoxContainer

const LABELS := {
    "open": "Controls   F1", "enter": "Explore   ·   WASD + mouse   ·   Esc to return",
    "room": "Room", "desk": "Desk", "drift": "Camera drift",
    "speed": "Mouse sensitivity", "exit": "Quit",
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
    var drift := CheckButton.new()
    drift.text = LABELS.drift
    drift.toggled.connect(func(enabled: bool): app.drift = enabled)
    column.add_child(drift)
    var label := Label.new()
    label.text = LABELS.speed
    column.add_child(label)
    var speed := HSlider.new()
    speed.min_value = 1
    speed.max_value = 10
    speed.value = app.sensitivity * 2000
    speed.value_changed.connect(func(value: float): app.sensitivity = value / 2000)
    column.add_child(speed)
    explore = button(column, "enter", app.switch_mode.bind(AppController.Mode.IMMERSIVE))
    button(column, "exit", get_tree().quit)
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
