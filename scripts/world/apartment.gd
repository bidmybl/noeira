extends Node3D

const METAL := "272533"
const OAK := "995f40"
const PAPER := "e7d6b7"
var materials := {}
var meshes := {}
var rng := RandomNumberGenerator.new()


func _ready() -> void:
    rng.seed = 431
    architecture()
    skyline()
    workspace()
    console_table()
    lounge()
    details()
    plant(Vector3(3.43, 0, -1.88), 1.0)
    plant(Vector3(-2.44, 0.78, 0.35), 0.33)


func finish(color: String, surface: String) -> Material:
    var key := color + surface
    if not materials.has(key):
        if surface in ["wood", "cloth"]:
            var mat := ShaderMaterial.new()
            mat.shader = preload("res://assets/runtime/shaders/surface.gdshader")
            mat.set_shader_parameter("tint", Color(color))
            mat.set_shader_parameter("wood", surface == "wood")
            materials[key] = mat
        else:
            var mat := StandardMaterial3D.new()
            mat.albedo_color = Color(color)
            mat.metallic = 0.45 if surface == "metal" else 0.0
            mat.roughness = 0.38 if surface == "metal" else 0.78
            materials[key] = mat
    return materials[key]


# Move a subdivided cube's vertices onto the rounded edges of an inset box.
func rounded(size: Vector3, radius: float) -> Mesh:
    var cube := BoxMesh.new()
    cube.size = Vector3.ONE
    cube.subdivide_width = 4
    cube.subdivide_height = 4
    cube.subdivide_depth = 4
    var arrays := cube.get_mesh_arrays()
    var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
    var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
    var inner := size * 0.5 - Vector3.ONE * radius
    for i in points.size():
        var v := points[i]
        var normal := (v - v.clampf(-0.1, 0.1)).normalized()
        normals[i] = normal
        points[i] = v.sign() * inner + normal * radius
    arrays[Mesh.ARRAY_VERTEX] = points
    arrays[Mesh.ARRAY_NORMAL] = normals
    arrays[Mesh.ARRAY_TANGENT] = null
    var result := ArrayMesh.new()
    result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    return result


func prop(mesh: Mesh, pos: Vector3, color: String, surface: String) -> MeshInstance3D:
    var item := MeshInstance3D.new()
    item.mesh = mesh
    item.material_override = finish(color, surface)
    item.position = pos
    add_child(item)
    return item


func box(pos: Vector3, size: Vector3, color: String, surface := "", bevel := 0.0) -> MeshInstance3D:
    var key := Vector4(size.x, size.y, size.z, bevel)
    if not meshes.has(key):
        if bevel > 0.0:
            meshes[key] = rounded(size, bevel)
        else:
            var cube := BoxMesh.new()
            cube.size = size
            meshes[key] = cube
    return prop(meshes[key], pos, color, surface)


func round_prop(pos: Vector3, radius: float, height: float, color: String) -> MeshInstance3D:
    var key := Vector2(radius, height)
    if not meshes.has(key):
        var cylinder := CylinderMesh.new()
        cylinder.radial_segments = 24
        cylinder.rings = 1
        cylinder.top_radius = radius
        cylinder.bottom_radius = radius
        cylinder.height = height
        meshes[key] = cylinder
    return prop(meshes[key], pos, color, "")


func architecture() -> void:
    box(Vector3(0, -0.06, 0), Vector3(8, 0.10, 6), METAL).name = "Floor"
    for i in 30:
        var cut := rng.randf_range(-2.6, 2.6)
        for span in [Vector2(-4, cut), Vector2(cut, 4)]:
            var center := Vector3((span.x+span.y)/2, -0.005, i*0.2-2.9)
            var color := ["88563f", "704637", "754731", "83523b"][i%4] as String
            box(center, Vector3(span.y-span.x-0.002, 0.01, 0.198), color, "wood")
    box(Vector3(0, 3.25, 0), Vector3(8, 0.1, 6), "b7afad")
    box(Vector3(0, 1.6, 3.05), Vector3(8, 3.2, 0.1), "8d7e78")
    box(Vector3(0, 0.06, 2.98), Vector3(8, 0.12, 0.04), METAL)
    for side in [-1, 1]:
        box(Vector3(side*4, 1.6, 0), Vector3(0.1, 3.2, 6), "918887")
        box(Vector3(side*3.93, 0.06, 0), Vector3(0.04, 0.12, 6), METAL)
        for fold in 14:
            var x: float = side*(3.92-fold*0.055)
            round_prop(Vector3(x, 1.6, -2.74+0.035*sin(fold)), 0.057, 3.12, "887584" if fold%2 else "635565").scale.z = 1.55
    for y in [0.07, 3.14]:
        box(Vector3(0, y, -2.96), Vector3(8, 0.14, 0.13), METAL, "metal")
    for x in [-3.6, -1.8, 0, 1.8, 3.6]:
        box(Vector3(x, 1.6, -2.96), Vector3(0.06, 3.2, 0.12), METAL, "metal")
        box(Vector3(x, 1.6, -2.895), Vector3(0.016, 3.2, 0.012), "605564", "metal")


func skyline() -> void:
    var towers: Array[Transform3D] = []
    for layer in 6:
        var depth := 76.0 + layer*15.0 + layer*layer*6.0
        var width := 11.0+layer*2.3
        var count := ceili(depth*2.5/width)
        for i in range(-count, count+1):
            var x := (i+rng.randf_range(-0.14, 0.14))*width
            var z := -depth-rng.randf_range(0, 6)
            var roof := rng.randf_range(-25, 1)+layer*2.7
            if absi(i+layer)%9 == 3:
                roof += 16.0
            if layer == 0 and i == 0:
                var roof_anchor := Marker3D.new()
                roof_anchor.name = "NearRoof"
                roof_anchor.position = Vector3(x, roof, z)
                add_child(roof_anchor)
            var scale3 := Vector3(width*0.84, roof+84, width*0.65)
            towers.append(Transform3D(Basis.from_scale(scale3), Vector3(x, roof-scale3.y/2, z)))
            if i%3 != 0:
                if i%5 == 0:
                    var mast := Vector3(0.24, 7, 0.24)
                    towers.append(Transform3D(Basis.from_scale(mast), Vector3(x, roof+3.5, z)))
                var cap := Vector3(width*0.45, 2.5, width*0.42)
                towers.append(Transform3D(Basis.from_scale(cap), Vector3(x, roof+1.25, z)))
    var batch := MultiMesh.new()
    batch.transform_format = MultiMesh.TRANSFORM_3D
    batch.use_custom_data = true
    batch.mesh = BoxMesh.new()
    batch.instance_count = towers.size()
    for i in towers.size():
        batch.set_instance_transform(i, towers[i])
        batch.set_instance_custom_data(i, Color(rng.randf(), 0, 0))
    var city := MultiMeshInstance3D.new()
    city.name = "Skyline"
    city.multimesh = batch
    city.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var facade := ShaderMaterial.new()
    facade.shader = preload("res://assets/runtime/shaders/skyline.gdshader")
    city.material_override = facade
    add_child(city)


func books(origin: Vector3) -> void:
    for i in 3:
        var pivot := origin + Vector3(0, i*0.038, 0)
        var angle := (i-1)*0.13
        var cover := ["664238", "344155", "96564b"][i] as String
        for y in [0.002, 0.036]:
            box(pivot+Vector3(0, y, 0), Vector3(0.23, 0.004, 0.16), cover).rotation.y = angle
        box(pivot+Vector3(0, 0.019, 0), Vector3(0.222, 0.03, 0.15), PAPER).rotation.y = angle


func workspace() -> void:
    box(Vector3(-1.65, 0.74, 0.55), Vector3(2, 0.08, 0.8), OAK, "wood", 0.014)
    for x in [-2.56, -0.74]:
        for z in [0.24, 0.86]:
            box(Vector3(x, 0.35, z), Vector3(0.055, 0.7, 0.055), METAL, "metal")
        box(Vector3(x, 0.035, 0.55), Vector3(0.052, 0.05, 0.64), METAL)
    box(Vector3(-1.85, 0.79, 0.38), Vector3(0.3, 0.02, 0.18), METAL, "metal", 0.008)
    box(Vector3(-1.85, 0.93, 0.35), Vector3(0.055, 0.27, 0.04), METAL, "metal")
    box(Vector3(-1.85, 1.105, 0.36), Vector3(0.73, 0.42, 0.04), "171620", "metal", 0.012).name = "Monitor"
    var display := ShaderMaterial.new()
    display.shader = preload("res://assets/runtime/shaders/monitor.gdshader")
    var screen := box(Vector3(-1.85, 1.11, 0.382), Vector3(0.704, 0.38, 0.005), METAL)
    screen.name = "Display"
    screen.material_override = display
    box(Vector3(-1.85, 0.792, 0.71), Vector3(0.42, 0.024, 0.145), METAL, "metal", 0.008)
    for i in 14:
        for j in 4:
            box(Vector3(-2.038+i*0.029, 0.807, 0.666+j*0.03), Vector3(0.026, 0.008, 0.026), "66565a")
    books(Vector3(-2.39, 0.78, 0.74))
    # Analog clock on the desk.
    var pivot := Vector3(-0.82, 0.891, 0.34)
    round_prop(pivot, 0.111, 0.06, METAL).rotation.x = PI/2
    round_prop(pivot+Vector3(0, 0, 0.031), 0.099, 0.005, PAPER).rotation.x = PI/2
    for i in 12:
        var angle := i * TAU / 12
        var tick := pivot + Vector3(-sin(angle)*0.085, cos(angle)*0.085, 0.034)
        box(tick, Vector3(0.003, 0.013, 0.001), METAL).rotation.z = angle
    for id in ["HourHand", "MinuteHand"]:
        var joint := Node3D.new()
        joint.name = id
        joint.position = pivot + Vector3.BACK * (0.037 if id == "HourHand" else 0.041)
        add_child(joint)
        var length := 0.053 if id == "HourHand" else 0.071
        var hand := box(joint.position + Vector3.UP*length/2, Vector3(0.006, length, 0.003), METAL)
        hand.reparent(joint)


func lounge() -> void:
    box(Vector3(1.65, 0.014, -0.62), Vector3(3.4, 0.028, 2.7), "864552", "cloth", 0.011)
    for i in [-1, 1]:
        box(Vector3(1.65, 0.029, -0.62+i*1.24), Vector3(3.22, 0.002, 0.018), "ce956e", "cloth")
        for z in [-1.98, -1.42]:
            round_prop(Vector3(2+i*0.78, 0.095, z), 0.038, 0.19, OAK)
        box(Vector3(2+i*0.843, 0.455, -1.7), Vector3(0.164, 0.46, 0.86), "ad8074", "cloth", 0.07)
        box(Vector3(2+i*0.38, 0.39, -1.59), Vector3(0.76, 0.2, 0.62), "ce9e8d", "cloth", 0.08)
        box(Vector3(2+i*0.38, 0.665, -1.978), Vector3(0.76, 0.55, 0.205), "bd9086", "cloth", 0.09).rotation.x = -0.13
    box(Vector3(2, 0.245, -1.7), Vector3(1.82, 0.16, 0.82), "946f6b", "cloth", 0.05)
    box(Vector3(2.49, 0.666, -1.73), Vector3(0.41, 0.41, 0.17), "505571", "cloth", 0.08).rotation = Vector3(-0.25, 0.15, -0.21)
    round_prop(Vector3(1.65, 0.21, -0.49), 0.15, 0.39, METAL)
    round_prop(Vector3(1.65, 0.42, -0.49), 0.375, 0.05, OAK).material_override = finish(OAK, "wood")
    books(Vector3(1.64, 0.445, -0.49))


func plant(origin: Vector3, factor: float) -> void:
    round_prop(origin+Vector3.UP*0.19*factor, 0.18*factor, 0.38*factor, "a97a58")
    round_prop(origin+Vector3.UP*0.38*factor, 0.16*factor, 0.01*factor, "382825")
    var leaf := SphereMesh.new()
    leaf.radial_segments = 10
    leaf.rings = 5
    round_prop(origin+Vector3.UP*1.013*factor, 0.016*factor, 1.306*factor, "52442e")
    for i in 19:
        var angle := i*2.4
        var height := (0.46+i*0.047)*factor
        var center := origin + Vector3.UP*(height+0.36*factor)
        var length := 0.22*factor
        var direction := Vector3(sin(angle), 0, cos(angle))
        var blade := prop(leaf, center+direction*length, "52725a" if i%2 else "344f43", "")
        blade.scale = Vector3(0.22, 0.052, 0.48)*factor
        blade.rotation = Vector3(0.56-i*0.068, angle, 0.18)


func details() -> void:
    # Shallow wall shelves leave the path along the desk open.
    for y in [0.83, 1.48, 2.13]:
        box(Vector3(-3.78, y, 0.12), Vector3(0.34, 0.048, 2.46), OAK, "wood", 0.008)
        for i in 12:
            var h := rng.randf_range(0.18, 0.34)
            var spine := ["aa7657", "524659", "915447", "bda58b", "576376"][i%5] as String
            var z := 0.53+i*0.053
            box(Vector3(-3.79, y+0.024+h/2, z), Vector3(0.204, h, 0.05), spine)
            box(Vector3(-3.687, y+0.07, z), Vector3(0.002, 0.008, 0.046), PAPER)
        for z in [-0.98, 1.19]:
            box(Vector3(-3.87, y-0.09, z), Vector3(0.15, 0.14, 0.023), METAL)
        books(Vector3(-3.77, y+0.024, -0.7))
    plant(Vector3(-3.77, 1.505, -0.12), 0.34)
    for i in 3:
        var x := (i-1)*0.82
        box(Vector3(x, 1.68, 2.964), Vector3(0.68, 0.96, 0.054), METAL)
        box(Vector3(x, 1.68, 2.93), Vector3(0.63, 0.91, 0.017), PAPER)
        var ink := ["996754", "69586b", "435068"][i] as String
        round_prop(Vector3(x, 1.75-i*0.09, 2.914), 0.22, 0.016, ink).rotation.x = PI/2
    # Reading chair tucked under the leading edge of the desk.
    for x in [-2.18, -1.76]:
        for z in [1.01, 1.44]:
            box(Vector3(x, 0.21, z), Vector3(0.037, 0.42, 0.037), OAK, "wood")
        box(Vector3(x, 0.66, 1.44), Vector3(0.038, 0.53, 0.038), OAK, "wood")
    box(Vector3(-1.97, 0.435, 1.22), Vector3(0.54, 0.092, 0.54), "704345", "cloth", 0.042)
    box(Vector3(-1.97, 0.81, 1.455), Vector3(0.525, 0.26, 0.087), "945c48", "cloth", 0.04)
    var bounce := OmniLight3D.new()
    bounce.name = "ShelfLight"
    bounce.position = Vector3(-3.04, 1.68, -0.39)
    bounce.light_color = Color("ffba7b")
    bounce.light_energy = 0.62
    bounce.omni_range = 2.95
    add_child(bounce)


func console_table() -> void:
    var surface := ObjectRegistry.SURFACE
    var center := surface.get_center()
    var top := ObjectRegistry.HEIGHT
    box(Vector3(center.x, top-0.03, center.y), Vector3(surface.size.x, 0.06, surface.size.y), OAK, "wood", 0.01)
    for x in [-2.9, -0.7]:
        box(Vector3(x, 0.38, center.y), Vector3(0.05, 0.76, 0.49), METAL, "metal")
    box(Vector3(0, 1.6, -2.85), Vector3(7.86, 3.04, 0.035), "756478", "cloth").name = "Blind"
    box(Vector3(0, 3.07, -2.85), Vector3(7.86, 0.09, 0.09), METAL).name = "Roller"
