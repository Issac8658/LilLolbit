extends Window
class_name Settings
# shit code ^^

static var lolbit_scale : int = 1
static var interface_scale : int = 1
static var volume : int = 100

const CONFIG_PATH := "user://settings.cfg"

@onready var main_window := get_tree().root

@export var titlebar : Control
@export var close_button : Button
@export var hide_button : Button
@export var lolbit_scale_spinbox : SpinBox
@export var interface_scale_spinbox : SpinBox
@export var volume_spinbox : SpinBox

var config := ConfigFile.new()

var base_lolbit_size : Vector2i
var base_settings_size : Vector2i

func _ready() -> void:
	base_lolbit_size = main_window.size
	base_settings_size = size
	
	lolbit_scale_spinbox.value_changed.connect(func(value):
		lolbit_scale = value
		set_scale(main_window, base_lolbit_size, lolbit_scale)
	)
	
	interface_scale_spinbox.value_changed.connect(func(value):
		interface_scale = value
		set_scale(self, base_settings_size, interface_scale)
	)
	
	volume_spinbox.value_changed.connect(func(value):
		volume = value
		AudioServer.set_bus_volume_linear(0, volume / 100.0)
	)
	
	titlebar.gui_input.connect(func (event):
		if event is InputEventMouseButton:
			if event.pressed && event.button_index == MOUSE_BUTTON_LEFT:
				start_drag()
	)
	
	hide_button.pressed.connect(func (): mode = MODE_MINIMIZED)
	close_button.pressed.connect(func():
		save_conf()
		hide()
	)
	
	load_conf()

func save_conf() -> void:
	config.set_value("Lolbit", "scale", lolbit_scale)
	config.set_value("Interface", "scale", interface_scale)
	config.set_value("Lolbit", "volume", volume)
	config.save(CONFIG_PATH)

func load_conf() -> void:
	config.load(CONFIG_PATH)
	
	lolbit_scale = config.get_value("Lolbit", "scale", lolbit_scale)
	interface_scale = config.get_value("Interface", "scale", interface_scale)
	volume = config.get_value("Lolbit", "volume", volume)
	
	lolbit_scale_spinbox.value = lolbit_scale
	interface_scale_spinbox.value = interface_scale
	volume_spinbox.value = volume

func set_scale(win : Window, base_size : Vector2i, scale : int) -> void:
	win.size = base_size * scale
	win.content_scale_factor = scale
