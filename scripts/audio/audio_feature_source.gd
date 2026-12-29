class_name AudioFeatureSource
extends RefCounted

enum Source { OFF, TEST }
const MAX_GAIN := 0.18
var source := Source.OFF
var valid := false
var intensity := 0.6
var bands := Vector3.ZERO
var elapsed := 0.0


func enable_test(enabled: bool) -> void:
    source = Source.TEST if enabled else Source.OFF
    elapsed = 0.0
    valid = false


func sample(delta: float, reduced: bool) -> float:
    if source == Source.OFF or reduced:
        return smooth(Vector3.ZERO, delta, false)
    elapsed += delta
    # Synthetic normalized features only. No audio device or PCM.
    var value := Vector3(sin(elapsed*1.7),sin(elapsed*2.1),sin(elapsed*2.8))
    return smooth(value*0.5 + Vector3.ONE*0.5, delta, true)


func smooth(input: Vector3, delta: float, connected: bool) -> float:
    valid = connected and input.is_finite()
    var target := input.clampf(0,1) if valid else Vector3.ZERO
    bands = bands.lerp(target, 1.0-exp(-3.0*maxf(0,delta)))
    if not valid and bands.length_squared() < 0.000001:
        bands = Vector3.ZERO
    return bands.dot(Vector3(0.5,0.3,0.2)) * clampf(intensity,0,1) * MAX_GAIN
