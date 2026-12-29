class_name WorldObjects
extends Node

const VERBS := {"ToggleLight": "Switch lamp", "ToggleDisplay": "Switch display",
    "ToggleBlind": "Move blind", "SetTint": "Change tint", "ShowWorldTime": "Read clock"}
var registry := ObjectRegistry.new()
var room: Node3D
var climate: EnvironmentController
var targets: Array[Interactable] = []
var props := {}
var hint := Label.new()
var reading := 0.0


func setup(world: Node3D, source: EnvironmentController, overlay: CanvasLayer) -> void:
    room = world
    climate = source
    overlay.add_child(hint)
    hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.grow_horizontal = Control.GROW_DIRECTION_BOTH
    hint.position.y += 32
    hint.add_theme_constant_override("outline_size", 5)
    hint.hide()
    registry.edited.connect(refresh)
    climate.changed.connect(illuminate)
    refresh()


func illuminate() -> void:
    var active := climate.lights and registry.lamp
    room.get_node("DeskLamp/Pool").visible = active
    room.get_node("DeskLamp/Diffuser").visible = active
    room.get_node("HourHand").rotation.z = -TAU * climate.hour / 12
    room.get_node("MinuteHand").rotation.z = -TAU * climate.hour
    for id in props:
        var item: Dictionary = registry.items[id]
        if item.kind == "Lamp":
            props[id].get_node("Pool").visible = item.on and climate.lights
            props[id].get_node("Diffuser").visible = item.on and climate.lights
        elif item.kind == "Clock":
            props[id].get_node("Time").text = clock_text()


func clock_text() -> String:
    var minutes := floori(climate.hour * 60 + 0.00001)
    return "%02d:%02d" % [minutes / 60, minutes % 60]


func prefab(data: Dictionary, preview := false) -> Node3D:
    var node: Node3D
    var color: Color = ObjectRegistry.COLORS[int(data.color)]
    if data.kind == "Lamp":
        node = preload("res://scenes/objects/lamp.tscn").instantiate()
        node.scale = Vector3.ONE * 0.45
        var light := node.get_node("Pool") as OmniLight3D
        light.shadow_enabled = false
        light.light_energy = 0.09
        light.omni_range = 0.75
        light.light_color = color
        light.visible = not preview
        var brass := StandardMaterial3D.new()
        brass.albedo_color = color
        node.get_node("Shade").material_override = brass
    else:
        var body := MeshInstance3D.new()
        node = Node3D.new()
        node.add_child(body)
        var mat := StandardMaterial3D.new()
        mat.albedo_color = color
        body.material_override = mat
        if data.kind == "Clock":
            var housing := BoxMesh.new()
            housing.size = Vector3(0.23, 0.12, 0.08)
            body.mesh = housing
            body.position.y = 0.06
            var face := Label3D.new()
            face.name = "Time"
            face.text = clock_text()
            face.font_size = 48
            face.pixel_size = 0.0014
            face.position = Vector3(0, 0.06, 0.042)
            node.add_child(face)
        else:
            var sculpture := TorusMesh.new()
            sculpture.outer_radius = 0.115
            sculpture.inner_radius = 0.058
            body.mesh = sculpture
            body.rotation.x = PI/2
            body.position.y = 0.115
    pose(node, data)
    return node


func pose(node: Node3D, data: Dictionary) -> void:
    node.position = Vector3(data.x, ObjectRegistry.HEIGHT, data.z)
    node.rotation.y = data.turn * PI/2


func refresh() -> void:
    room.get_node("Blind").visible = registry.blind
    room.get_node("Display").visible = registry.monitor
    targets = [
        Interactable.new("desk", Vector3(-1.12,1.04,0.46), Vector3(0.46,0.54,0.4)),
        Interactable.new("screen", Vector3(-1.85,1.105,0.36), Vector3(0.73,0.42,0.06)),
        Interactable.new("time", Vector3(-0.82,0.891,0.34), Vector3(0.22,0.23,0.12)),
        Interactable.new("shade", Vector3(0,1.6,-2.85), Vector3(7.85,3.04,0.06)),
    ]
    for node in props.values():
        room.remove_child(node)
        node.queue_free()
    props.clear()
    for data in registry.items.values():
        var node := prefab(data)
        props[data.id] = node
        room.add_child(node)
        targets.append(Interactable.new(data.id, node.position + Vector3.UP*0.12, Vector3(0.31,0.25,0.31)))
    illuminate()


func aim(camera: Camera3D) -> String:
    var nearest := 2.6
    var id := ""
    for target in targets:
        var dist := target.distance(camera.global_position, -camera.global_basis.z)
        if dist < nearest:
            nearest = dist
            id = target.id
    return id


func interact(camera: Camera3D) -> void:
    var id := aim(camera)
    var action := registry.action(id)
    if action == "ToggleLight" and not climate.lights:
        climate.set_lights(true)
        if (id == "desk" and registry.lamp) or (id != "desk" and registry.items[id].on):
            return
    if registry.dispatch(id, action):
        if action == "ShowWorldTime":
            reading = 2.5


func guide(camera: Camera3D, delta: float) -> void:
    reading = maxf(0, reading - delta)
    var action := registry.action(aim(camera))
    hint.visible = reading > 0 or not action.is_empty()
    hint.text = clock_text() if reading > 0 else "E  ·  " + VERBS.get(action, "")
