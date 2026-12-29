class_name StateStore
extends RefCounted

const FLAGS := ["local","rain","reduced","lights","lamp","monitor","blind","drift","paused"]
var path: String


func _init(filename := "user://first_light.json") -> void:
    path = filename


static func snapshot(app: AppController) -> Dictionary:
    var env := app.climate
    var reg := app.objects.registry
    return {"schema": 1, "world": String(app.world.id), "preset": app.preset,
        "hour": minf(env.target, 23.99), "local": env.local, "paused": env.paused,
        "rain": env.raining, "reduced": env.reduced, "lights": env.lights,
        "lamp": reg.lamp, "monitor": reg.monitor, "blind": reg.blind,
        "items": reg.items.values().duplicate(true), "drift": app.drift,
        "sensitivity": app.sensitivity, "quality": app.quality, "cap": app.cap}


static func valid(data: Variant) -> bool:
    if not data is Dictionary or data.size() != 17:
        return false
    for key in FLAGS:
        if not data.get(key) is bool:
            return false
    if not ObjectRegistry.number(data.get("schema"), 1, 1):
        return false
    if not data.get("world") is String or data.world != "horizon_apartment":
        return false
    if not ObjectRegistry.number(data.get("preset"), 0, 1, true):
        return false
    if not ObjectRegistry.number(data.get("hour"), 0, 23.99):
        return false
    if not ObjectRegistry.number(data.get("sensitivity"), 0.0005, 0.005):
        return false
    if not ObjectRegistry.number(data.get("quality"), 0, 2, true):
        return false
    if not ObjectRegistry.number(data.get("cap"), 15, 30, true) or int(data.cap) not in [15,30]:
        return false
    if not data.get("items") is Array or data.items.size() > ObjectRegistry.LIMIT:
        return false
    var trial := ObjectRegistry.new()
    for entry in data.items:
        if not entry is Dictionary or not trial.put(entry):
            return false
    return true


func read_file(file_path: String) -> Dictionary:
    var file := FileAccess.open(file_path, FileAccess.READ)
    if not file or file.get_length() > 32768:
        return {}
    var json := JSON.new()
    if json.parse(file.get_as_text()) == OK and valid(json.data):
        return json.data
    return {}


func read() -> Dictionary:
    var data := read_file(path)
    if data.is_empty() and FileAccess.file_exists(path):
        push_warning("Invalid world save. Trying last good backup or defaults.")
    return read_file(path + ".bak") if data.is_empty() else data


func write(data: Dictionary) -> bool:
    if not valid(data):
        return false
    var tmp := path + ".tmp"
    var file := FileAccess.open(tmp, FileAccess.WRITE)
    if not file:
        return false
    file.store_string(JSON.stringify(data))
    file.flush()
    file.close()
    if read_file(tmp).is_empty():
        return false
    if not read_file(path).is_empty():
        if DirAccess.copy_absolute(path, path + ".bak.tmp") != OK or DirAccess.rename_absolute(path + ".bak.tmp", path + ".bak") != OK:
            return false
    return DirAccess.rename_absolute(tmp, path) == OK


func restore(app: AppController) -> void:
    var data := read()
    if data.is_empty():
        return
    var env := app.climate
    env.set_manual(data.hour)
    if data.local:
        env.set_local(true)
    env.set_rain(data.rain)
    env.set_reduced(data.reduced)
    env.set_lights(data.lights)
    env.advance(8)
    env.set_paused(data.paused)
    app.preset = int(data.preset)
    app.drift = data.drift
    app.sensitivity = data.sensitivity
    app.quality = int(data.quality)
    app.cap = int(data.cap)
    var reg := app.objects.registry
    reg.items.clear()
    reg.lamp = data.lamp
    reg.monitor = data.monitor
    reg.blind = data.blind
    for item in data.items:
        reg.put(item)
    app.objects.refresh()
