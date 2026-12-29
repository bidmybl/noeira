class_name DesktopHost
extends RefCounted

enum Status { STANDALONE, ATTACHED }
var status := Status.STANDALONE
var last_error: Error = OK


func capabilities() -> Dictionary:
    return {"os": OS.get_name(), "display": DisplayServer.get_name(),
        "session": OS.get_environment("XDG_SESSION_TYPE"),
        "desktop": OS.get_environment("XDG_CURRENT_DESKTOP"),
        "native": false}


func attach(opt_in: bool) -> Error:
    if status == Status.ATTACHED:
        return OK
    if not opt_in:
        last_error = ERR_UNAUTHORIZED
    elif not capabilities().native:
        last_error = ERR_UNAVAILABLE
    else:
        last_error = _attach()
        if last_error == OK:
            status = Status.ATTACHED
        else:
            _detach()
    return last_error


func detach() -> void:
    if status == Status.ATTACHED:
        _detach()
    status = Status.STANDALONE


func _attach() -> Error:
    return ERR_UNAVAILABLE


func _detach() -> void:
    pass
