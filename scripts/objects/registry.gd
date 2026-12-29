class_name ObjectRegistry
extends RefCounted

signal edited
const ACTIONS := {"Lamp": "ToggleLight", "Decor": "SetTint", "Clock": "ShowWorldTime"}
const COLORS := [Color("de9662"), Color("779c9e"), Color("aa7c93")]
const SURFACE := Rect2(-3.0, -2.54, 2.4, 0.62)
const HEIGHT := 0.82
const RADIUS := 0.174
const LIMIT := 6
var items := {}
var lamp := true
var monitor := true
var blind := false


static func number(value: Variant, low: float, high: float, whole := false) -> bool:
    if typeof(value) not in [TYPE_FLOAT, TYPE_INT]:
        return false
    return is_finite(value) and value >= low and value <= high and (not whole or value == int(value))


static func make(id: String, kind: String, pos: Vector2) -> Dictionary:
    return {"id": id, "kind": kind, "x": pos.x, "z": pos.y, "turn": 0,
        "color": 0, "on": true, "action": ACTIONS.get(kind, "")}


func accepts(data: Dictionary, moving := false) -> bool:
    if data.size() != 8 or not data.has_all(["id","kind","x","z","turn","color","on","action"]):
        return false
    if not data.id is String or not data.id.begins_with("prop_") or data.id.length() > 24:
        return false
    if not data.id.is_valid_identifier() or items.has(data.id) != moving:
        return false
    if not moving and items.size() >= LIMIT:
        return false
    if not data.kind is String or not ACTIONS.has(data.kind) or not data.on is bool:
        return false
    if moving and items[data.id].kind != data.kind:
        return false
    if not data.action is String or data.action not in ["", ACTIONS[data.kind]]:
        return false
    if not number(data.turn, 0, 3, true) or not number(data.color, 0, COLORS.size()-1, true):
        return false
    if not number(data.x, -4, 4) or not number(data.z, -3, 3):
        return false
    var pos := Vector2(data.x, data.z)
    if not SURFACE.grow(-RADIUS).has_point(pos):
        return false
    for other in items.values():
        if other.id != data.id and pos.distance_to(Vector2(other.x, other.z)) < 2 * RADIUS:
            return false
    return true


func put(data: Dictionary, moving := false) -> bool:
    if not accepts(data, moving):
        return false
    items[data.id] = data.duplicate()
    edited.emit()
    return true


func remove(id: String) -> bool:
    if not items.erase(id):
        return false
    edited.emit()
    return true


func action(id: String) -> String:
    if items.has(id):
        return items[id].action
    return {"desk": "ToggleLight", "screen": "ToggleDisplay",
        "shade": "ToggleBlind", "time": "ShowWorldTime"}.get(id, "")


func dispatch(id: String, requested: String) -> bool:
    if requested.is_empty() or action(id) != requested:
        return false
    match requested:
        "ToggleLight":
            if id == "desk":
                lamp = not lamp
            else:
                items[id].on = not items[id].on
        "ToggleDisplay":
            monitor = not monitor
        "ToggleBlind":
            blind = not blind
        "SetTint":
            items[id].color = (int(items[id].color) + 1) % COLORS.size()
        "ShowWorldTime":
            return true
        _:
            return false
    edited.emit()
    return true
