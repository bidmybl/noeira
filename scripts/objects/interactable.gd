class_name Interactable
extends RefCounted

var id: String
var bounds: AABB


func _init(key: String, center: Vector3, size: Vector3) -> void:
    id = key
    bounds = AABB(center - size / 2, size)


func distance(origin: Vector3, ray: Vector3) -> float:
    var hit: Variant = bounds.intersects_ray(origin, ray)
    return INF if hit == null else origin.distance_to(hit)
