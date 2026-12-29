class_name WorldDescriptor
extends Resource

@export var id: StringName
@export var display_name: String
@export var entry_scene: PackedScene
@export var views: Array[Transform3D]
@export var atmosphere: StringName
@export var object_types: Array[StringName]

# Horizontal coordinates are (x, z). Reserve clearance around the camera.
@export var floor_bounds: Rect2
@export var obstacles: Array[Rect2]
const RADIUS := 0.28


func walk(start: Vector3, displacement: Vector3) -> Vector3:
    var point := Vector2(start.x, start.z)
    var bounds := floor_bounds.grow(-RADIUS)
    var target := (point + Vector2(displacement.x, displacement.z)).clamp(
        bounds.position, bounds.end)
    # Sweep each axis to prevent tunnelling and slide along blocked edges.
    for axis in 2:
        var other := 1 - axis
        for footprint in obstacles:
            var box := footprint.grow(RADIUS)
            if point[other] <= box.position[other] or point[other] >= box.end[other]:
                continue
            if point[axis] <= box.position[axis]:
                target[axis] = minf(target[axis], box.position[axis])
            elif point[axis] >= box.end[axis]:
                target[axis] = maxf(target[axis], box.end[axis])
        point[axis] = target[axis]
    return Vector3(point.x, start.y, point.y)
