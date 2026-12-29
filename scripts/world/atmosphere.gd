extends Node

const DROP_COUNT := 1800
var state: EnvironmentController
var env: Environment
var sun: DirectionalLight3D
var city: ShaderMaterial
var shelf: OmniLight3D
var drops := MultiMeshInstance3D.new()
var rain := ShaderMaterial.new()
var elapsed := 0.0
var features := preload("res://scripts/audio/audio_feature_source.gd").new()


func setup(source: EnvironmentController, room: Node3D) -> void:
    state = source
    env = $"../Dusk".environment
    sun = $"../Skylight"
    city = room.get_node("Skyline").material_override
    shelf = room.get_node("ShelfLight")
    build_rain(room)
    state.changed.connect(apply)
    apply()


func build_rain(room: Node3D) -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 734
    var streak := QuadMesh.new()
    streak.size = Vector2(0.012, 0.23)
    var batch := MultiMesh.new()
    batch.transform_format = MultiMesh.TRANSFORM_3D
    batch.use_custom_data = true
    batch.mesh = streak
    batch.instance_count = DROP_COUNT
    for i in DROP_COUNT:
        var pos := Vector3(rng.randf_range(-10, 9), 1.6, rng.randf_range(-9, -3.25))
        batch.set_instance_transform(i, Transform3D(Basis.IDENTITY, pos))
        batch.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), 0))
    drops.name = "ExteriorRain"
    drops.multimesh = batch
    drops.custom_aabb = AABB(Vector3(-11, -3.1, -9), Vector3(22, 9.4, 5.8))
    drops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    rain.shader = preload("res://assets/runtime/shaders/rain.gdshader")
    drops.material_override = rain
    room.add_child(drops)


func _process(delta: float) -> void:
    state.advance(delta)
    if features.source != features.Source.OFF or features.bands != Vector3.ZERO:
        city.set_shader_parameter("reaction", features.sample(delta, state.reduced))
    if drops.visible and not state.paused:
        elapsed += delta
        rain.set_shader_parameter("phase", elapsed)


func apply() -> void:
    var h := state.hour
    var day := smoothstep(5.5, 8.0, h) * (1.0 - smoothstep(16.0, 19.0, h))
    var dawn := 1.0 - smoothstep(0.0, 2.0, absf(h - 6.0))
    var dusk := 1.0 - smoothstep(0.0, 2.0, absf(h - 19.0))
    var wet := state.wetness
    var sky := env.sky.sky_material as ShaderMaterial
    sky.set_shader_parameter("day", day)
    sky.set_shader_parameter("dawn", dawn)
    sky.set_shader_parameter("dusk", dusk)
    sky.set_shader_parameter("wet", wet)
    city.set_shader_parameter("day", day)
    city.set_shader_parameter("twilight", dawn + dusk)
    city.set_shader_parameter("wet", wet)
    var warm := Color("ffbf89")
    sun.light_color = Color("acb8ff").lerp(Color.WHITE, day).lerp(warm, dawn)
    sun.light_specular = 0.32
    sun.light_energy = (0.085 + day * 0.58 + dawn * 0.26 + dusk * 0.175) * (1.0 - wet * 0.72)
    sun.rotation.x = -0.32 - day * 0.82 - 0.13 * dusk
    sun.rotation.y = PI + 0.55 * sin(TAU * h / 24.0)
    env.ambient_light_color = Color("99a5ed").lerp(Color("f2ddcd"), day + dawn * 0.45)
    env.ambient_light_energy = (0.32 + day * 0.39 + dawn * 0.2 + dusk * 0.1) * (1.0 - 0.14 * wet)
    shelf.visible = state.lights
    shelf.light_energy = 0.62 - day * 0.38
    drops.visible = wet > 0.0 and not state.reduced
    rain.set_shader_parameter("amount", wet)
