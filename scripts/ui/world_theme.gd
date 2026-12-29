extends Theme


func box(fill: String, margin: int, border := "") -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = Color(fill)
    style.set_corner_radius_all(7)
    style.set_content_margin_all(margin)
    if not border.is_empty():
        style.border_color = Color(border)
        style.set_border_width_all(1)
    return style


func _init() -> void:
    default_font_size = 16
    set_stylebox("panel","PanelContainer",box("151722ed",16,"635874"))
    var focus := box("00000000",0,"ffd6a2")
    focus.set_border_width_all(2)
    for type in ["Button","OptionButton","CheckButton","HSlider"]:
        set_stylebox("focus",type,focus)
        set_color("font_color",type,Color("f6eee7"))
        set_color("font_hover_color",type,Color("ffdbad"))
        set_color("font_pressed_color",type,Color("ffdbad"))
    set_stylebox("normal","Button",box("343445dc",7))
    set_stylebox("hover","Button",box("504660",7))
    set_stylebox("pressed","Button",box("654e63",7))
    set_color("font_color","Label",Color("eae4de"))
    set_constant("separation","HBoxContainer",6)
