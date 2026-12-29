class_name CreatorPanel
extends PanelContainer

const TITLES := ["Add Lamp", "Add Decor", "Add Clock"]
var app: AppController
var reg: ObjectRegistry
var draft := {}
var ghost: Node3D
var selection := OptionButton.new()
var binding := CheckButton.new()
var status := Label.new()
var edit := VBoxContainer.new()
var confirm := ConfirmationDialog.new()
var moving := false
var valid := false


func add_button(parent: Control, title: String, callback: Callable) -> Button:
    var button := Button.new()
    button.text = title
    button.pressed.connect(callback)
    parent.add_child(button)
    return button


func setup(controller: AppController) -> void:
    app = controller
    reg = app.objects.registry
    position = Vector2(18,18)
    var column := VBoxContainer.new()
    add_child(column)
    column.add_theme_constant_override("separation", 8)
    var heading := Label.new()
    heading.text = "Creator   ·   Window console"
    column.add_child(heading)
    for i in TITLES.size():
        add_button(column, TITLES[i], create.bind(String(app.world.object_types[i])))
    column.add_child(selection)
    selection.item_selected.connect(select)
    column.add_child(edit)
    add_button(edit, "Rotate   Q / E", rotate_item.bind(1))
    add_button(edit, "Change tint", tint)
    edit.add_child(binding)
    binding.toggled.connect(func(on: bool):
        draft.action = ObjectRegistry.ACTIONS[draft.kind] if on else "")
    add_button(edit, "Apply", commit)
    remove_button = add_button(edit, "Delete", ask_delete)
    column.add_child(status)
    add_button(column, "Return   Esc", app.recover)
    add_child(confirm)
    confirm.dialog_text = "Remove selected object?"
    confirm.confirmed.connect(func():
        if moving:
            reg.remove(draft.id)
        clear_draft())
    app.mode_changed.connect(mode_changed)
    hide()


var remove_button: Button


func mode_changed(mode: AppController.Mode) -> void:
    confirm.hide()
    clear_draft()
    visible = mode == AppController.Mode.CREATOR
    if visible:
        app.view.position = Vector3(-2.23,1.67,-0.52)
        app.view.look_at(Vector3(-2.23,0.96,-2.22))
        selection.grab_focus()


func clear_draft() -> void:
    if ghost:
        ghost.free()
    for node in app.objects.props.values():
        node.show()
    draft = {}
    edit.hide()
    selection.clear()
    selection.add_item("Select an object")
    for item in reg.items.values():
        selection.add_item(item.kind + "  ·  " + item.id)
    status.text = "%d / %d placed" % [reg.items.size(), ObjectRegistry.LIMIT]


func select(index: int) -> void:
    clear_draft()
    if index <= 0:
        return
    selection.select(index)
    moving = true
    draft = reg.items.values()[index-1].duplicate()
    app.objects.props[draft.id].hide()
    preview()


func create(kind: String) -> void:
    clear_draft()
    moving = false
    var i := 1
    while reg.items.has("prop_%d" % i):
        i += 1
    for slot in [2,3,1,4,0,5]:
        draft = ObjectRegistry.make("prop_%d" % i, kind, Vector2(-2.8+slot*0.4,-2.23))
        if reg.accepts(draft):
            break
    preview()


func preview() -> void:
    if ghost:
        ghost.free()
    ghost = app.objects.prefab(draft, true)
    app.objects.room.add_child(ghost)
    edit.show()
    remove_button.visible = moving
    binding.text = ObjectRegistry.ACTIONS[draft.kind]
    binding.set_pressed_no_signal(not draft.action.is_empty())
    update_preview()


func update_preview() -> void:
    valid = reg.accepts(draft, moving)
    ghost.visible = valid
    if valid:
        app.objects.pose(ghost, draft)
    status.text = "Click console to move" if valid else "Blocked or outside console"


func rotate_item(direction: int) -> void:
    draft.turn = posmod(int(draft.turn)+direction,4)
    update_preview()


func tint() -> void:
    draft.color = (int(draft.color)+1) % ObjectRegistry.COLORS.size()
    preview()


func commit() -> void:
    if valid and reg.put(draft, moving):
        clear_draft()


func ask_delete() -> void:
    if moving and not draft.is_empty():
        confirm.popup_centered()


func _unhandled_input(event: InputEvent) -> void:
    if not visible or confirm.visible:
        return
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        var origin := app.view.global_position
        var ray := app.view.project_ray_normal(event.position)
        if draft.is_empty():
            for target in app.objects.targets:
                if reg.items.has(target.id) and target.distance(origin,ray) < 4:
                    select(reg.items.keys().find(target.id)+1)
                    return
        else:
            var hit: Variant = Plane(Vector3.UP, ObjectRegistry.HEIGHT).intersects_ray(origin,ray)
            if hit != null:
                draft.x = hit.x
                draft.z = hit.z
                update_preview()
    elif event is InputEventKey and event.pressed and not event.echo and not draft.is_empty():
        if event.physical_keycode in [KEY_Q, KEY_E]:
            rotate_item(1 if event.physical_keycode == KEY_E else -1)
        elif event.keycode == KEY_DELETE:
            ask_delete()
