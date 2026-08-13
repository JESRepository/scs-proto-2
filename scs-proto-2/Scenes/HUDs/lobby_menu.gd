class_name LobbyMenu
extends Control
## menu system for creating and joining lobbies

@onready var open_host_submenu_button: Button = $VBoxContainer/OpenHostSubmenuButton
@onready var open_join_submenu_button: Button = $VBoxContainer/JoinSubmenuButton

@onready var host_submenu: ColorRect = $HostSubmenu
@onready var close_host_submenu_button: Button = $HostSubmenu/CloseHostSubmenu
@onready var lobby_type_selector: OptionButton = $HostSubmenu/VBoxContainer/LobbyTypeSelector
@onready var create_lobby_button: Button = $HostSubmenu/VBoxContainer/CreateLobbyButton

func _ready() -> void:
	_connect_buttons()
	_initialize_host_submenu()


func _connect_buttons() -> void:
	if not open_host_submenu_button.pressed.is_connected(_on_open_host_submenu_pressed):
		open_host_submenu_button.pressed.connect(_on_open_host_submenu_pressed)
	if not open_join_submenu_button.pressed.is_connected(_on_open_join_submenu_pressed):
		open_join_submenu_button.pressed.connect(_on_open_join_submenu_pressed)
	_connect_host_submenu()


func _connect_host_submenu() -> void:
	if not close_host_submenu_button.pressed.is_connected(_on_close_host_submenu_pressed):
		close_host_submenu_button.pressed.connect(_on_close_host_submenu_pressed)
	if not lobby_type_selector.item_selected.is_connected(_on_lobby_type_selector_changed):
		lobby_type_selector.item_selected.connect(_on_lobby_type_selector_changed)
	if not close_host_submenu_button.pressed.is_connected(_on_close_host_submenu_pressed):
		close_host_submenu_button.pressed.connect(_on_close_host_submenu_pressed)


func _initialize_host_submenu() -> void:
	var index : int = 0
	for n in Networking.LobbyType:
		lobby_type_selector.add_item(n)
		lobby_type_selector.set_item_metadata(index, n)


func _on_open_host_submenu_pressed() -> void:
	if not host_submenu.visible:
		host_submenu.visible = true


func _on_open_join_submenu_pressed() -> void:
	pass


func _on_close_host_submenu_pressed() -> void:
	if host_submenu.visible:
		host_submenu.visible = false


func _on_lobby_type_selector_changed() -> void:
	pass


func _on_create_lobby_button_pressed() -> void:
	pass
