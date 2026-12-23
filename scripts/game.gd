extends Node3D

const STAGES := [
	{"name":"Подготовка бисквита", "hint":"Добавь муку, яйца и сахар в чашу. Затем замеси тесто.", "action":"Замесить тесто"},
	{"name":"Выпечка", "hint":"Форма готова. Отправь бисквит в духовку и дождись готовности.", "action":"Испечь бисквит"},
	{"name":"Крем", "hint":"Взбей нежный лавандовый крем до воздушной консистенции.", "action":"Взбить крем"},
	{"name":"Сборка торта", "hint":"Соедини коржи и нанеси ровный слой крема.", "action":"Собрать торт"},
	{"name":"Украшение", "hint":"Добавь кремовые розетки, ягоды и съедобные цветы.", "action":"Украсить торт"},
	{"name":"Заказ выполнен!", "hint":"Торт готов. Клиент оценил твою работу. Можно принять следующий заказ.", "action":"Новый заказ"}
]

var stage_index := 0
var coins := 120
var experience := 0
var order_number := 1
var stage_label: Label
var hint_label: Label
var action_button: Button
var progress_label: Label
var coins_label: Label
var xp_label: Label
var cake_topping: Node3D
var cream_layer: MeshInstance3D
var bottom_sponge: MeshInstance3D
var top_sponge: MeshInstance3D
var cake_radius_factor := 1.0
var cake_height_factor := 1.0
var shape_picker: OptionButton
var size_picker: OptionButton
var filling_layer: MeshInstance3D
var filling_picker: OptionButton
var frosting_picker: OptionButton
var decor_picker: OptionButton
var oven_glow: OmniLight3D
var ingredient_status: Label
var order_title: Label

func _ready() -> void:
	_build_world()
	_build_interface()
	_update_interface()

func _material(color: Color, roughness: float = 0.7, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material

func _box(parent: Node3D, size: Vector3, pos: Vector3, material: Material, object_name: String = "Object") -> MeshInstance3D:
	var item := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = pos
	item.material_override = material
	item.name = object_name
	parent.add_child(item)
	return item

func _cylinder(parent: Node3D, top_radius: float, bottom_radius: float, height: float, pos: Vector3, material: Material, object_name: String = "Cylinder") -> MeshInstance3D:
	var item := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = 48
	item.mesh = mesh
	item.position = pos
	item.material_override = material
	item.name = object_name
	parent.add_child(item)
	return item

func _sphere(parent: Node3D, radius: float, pos: Vector3, material: Material) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 20
	mesh.rings = 12
	item.mesh = mesh
	item.position = pos
	item.material_override = material
	parent.add_child(item)
	return item

func _build_world() -> void:
	var cream := _material(Color("#f4e8d8"))
	var lavender := _material(Color("#89749f"))
	var deep_lavender := _material(Color("#594667"))
	var gold := _material(Color("#c49a55"), 0.28, 0.72)
	var marble := _material(Color("#d8c9bd"), 0.28)
	var wood := _material(Color("#76513f"))
	var steel := _material(Color("#aeb8bf"), 0.22, 0.78)
	var glass := _material(Color(0.78, 0.88, 0.94, 0.22), 0.08, 0.12)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var berry := _material(Color("#a52c59"), 0.35)
	var cake_mat := _material(Color("#e8c99e"), 0.82)
	var frosting := _material(Color("#c7a6d9"), 0.38)

	var floor := MeshInstance3D.new()
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(22, 22)
	floor.mesh = floor_mesh
	floor.position.y = -0.08
	floor.material_override = _material(Color("#b8a6b0"))
	add_child(floor)

	_box(self, Vector3(14, 4.0, 0.25), Vector3(0, 2.0, -5.0), cream, "BackWall")
	_box(self, Vector3(0.25, 4.0, 10.0), Vector3(-6.8, 2.0, 0), cream, "SideWall")
	_box(self, Vector3(7.5, 0.18, 3.8), Vector3(0, 0.88, 0.3), marble, "MainWorktop")
	_box(self, Vector3(7.7, 0.72, 4.0), Vector3(0, 0.38, 0.3), lavender, "IslandCabinet")
	_box(self, Vector3(7.6, 0.08, 4.0), Vector3(0, 0.78, 0.3), gold, "CounterTrim")

	for i in range(4):
		var x := -4.5 + float(i) * 2.7
		_box(self, Vector3(2.45, 1.65, 0.72), Vector3(x, 0.95, -4.45), lavender, "Cabinet")
		_box(self, Vector3(2.38, 0.08, 0.78), Vector3(x, 1.82, -4.45), marble, "CabinetTop")
		_box(self, Vector3(0.06, 0.72, 0.05), Vector3(x + 0.72, 0.98, -4.05), gold, "Handle")
	_box(self, Vector3(2.1, 1.65, 0.12), Vector3(-4.3, 1.45, -3.98), deep_lavender, "OvenBody")
	_box(self, Vector3(1.7, 0.85, 0.08), Vector3(-4.3, 1.42, -3.88), steel, "OvenDoor")
	_box(self, Vector3(1.5, 0.62, 0.04), Vector3(-4.3, 1.43, -3.82), deep_lavender, "OvenWindow")
	oven_glow = OmniLight3D.new()
	oven_glow.position = Vector3(-4.3, 1.45, -3.55)
	oven_glow.light_color = Color("#ff9d55")
	oven_glow.light_energy = 0.0
	oven_glow.omni_range = 2.5
	add_child(oven_glow)

	_box(self, Vector3(0.9, 0.16, 0.85), Vector3(-2.2, 1.05, -0.55), steel, "MixerBase")
	_box(self, Vector3(0.48, 0.75, 0.42), Vector3(-2.2, 1.48, -0.72), lavender, "MixerHead")
	_cylinder(self, 0.4, 0.48, 0.32, Vector3(-2.2, 1.15, -0.1), steel, "MixingBowl")
	_cylinder(self, 0.12, 0.12, 0.42, Vector3(-2.2, 1.35, -0.18), gold, "Whisk")

	_cylinder(self, 0.35, 0.35, 0.12, Vector3(-0.2, 1.0, -0.9), cream, "FlourBowl")
	_cylinder(self, 0.25, 0.25, 0.1, Vector3(0.75, 0.99, -0.85), gold, "SugarBowl")
	_cylinder(self, 0.24, 0.24, 0.12, Vector3(1.55, 1.0, -0.8), berry, "BerryBowl")
	_box(self, Vector3(0.9, 0.06, 0.45), Vector3(2.8, 0.99, -0.65), wood, "CuttingBoard")
	_box(self, Vector3(0.7, 0.05, 0.12), Vector3(2.75, 1.05, -0.65), steel, "Spatula")

	_cylinder(self, 0.8, 0.8, 0.12, Vector3(0.55, 1.02, 0.65), gold, "CakeStand")
	_cylinder(self, 0.16, 0.28, 0.48, Vector3(0.55, 0.78, 0.65), gold, "StandStem")
	bottom_sponge = _cylinder(self, 0.72, 0.72, 0.18, Vector3(0.55, 1.17, 0.65), cake_mat, "BottomSponge")
	cream_layer = _cylinder(self, 0.73, 0.73, 0.1, Vector3(0.55, 1.31, 0.65), frosting, "CreamLayer")
	filling_layer = _cylinder(self, 0.715, 0.715, 0.055, Vector3(0.55, 1.405, 0.65), berry, "FruitFilling")
	top_sponge = _cylinder(self, 0.69, 0.69, 0.18, Vector3(0.55, 1.45, 0.65), cake_mat, "TopSponge")
	cake_topping = Node3D.new()
	cake_topping.name = "CakeDecoration"
	add_child(cake_topping)
	for i in range(9):
		var angle := TAU * float(i) / 9.0
		_sphere(cake_topping, 0.105, Vector3(0.55 + cos(angle) * 0.47, 1.61, 0.65 + sin(angle) * 0.47), berry)
	_sphere(cake_topping, 0.13, Vector3(0.55, 1.64, 0.65), frosting)

	_box(self, Vector3(3.0, 0.12, 1.0), Vector3(4.0, 1.55, -3.5), gold, "DisplayBase")
	_box(self, Vector3(2.9, 0.95, 0.08), Vector3(4.0, 2.05, -3.95), glass, "DisplayGlassFront")
	_box(self, Vector3(0.08, 0.95, 0.95), Vector3(2.55, 2.05, -3.5), glass, "DisplayGlassSide")
	_box(self, Vector3(0.08, 0.95, 0.95), Vector3(5.45, 2.05, -3.5), glass, "DisplayGlassSide")
	for i in range(3):
		_cylinder(self, 0.22, 0.22, 0.18, Vector3(3.1 + float(i) * 0.85, 1.72, -3.35), frosting, "DisplayPastry")
		_sphere(self, 0.07, Vector3(3.1 + float(i) * 0.85, 1.88, -3.35), berry)

	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#34283d")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#bdaacb")
	environment.ambient_light_energy = 0.62
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = environment
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)
	var warm_light := OmniLight3D.new()
	warm_light.position = Vector3(1.0, 5.2, 1.0)
	warm_light.light_color = Color("#ffd8ad")
	warm_light.light_energy = 2.0
	warm_light.omni_range = 12.0
	add_child(warm_light)

	var camera := Camera3D.new()
	camera.position = Vector3(8.6, 10.2, 11.5)
	camera.look_at(Vector3(0, 0.7, -0.5), Vector3.UP)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 13.8
	add_child(camera)
	camera.current = true

func _panel(parent: Control, pos: Vector2, panel_size: Vector2, color: Color = Color(0.15, 0.11, 0.19, 0.94)) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.position = pos
	panel.size = panel_size
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Color("#c8a66b")
	style.set_border_width_all(1)
	style.set_corner_radius_all(14)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	return panel

func _label(text_value: String, font_size: int = 18, color: Color = Color("#fff4e8")) -> Label:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _build_interface() -> void:
	var layer := CanvasLayer.new()
	layer.name = "GameUI"
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	var header := _panel(root, Vector2(20, 16), Vector2(1240, 62), Color(0.16, 0.11, 0.2, 0.94))
	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 24)
	header.add_child(header_row)
	header_row.add_child(_label("✦  DREAM BAKERY", 23, Color("#f3d9a5")))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(spacer)
	coins_label = _label("Монеты: 120", 18, Color("#f4d28f"))
	header_row.add_child(coins_label)
	xp_label = _label("Опыт: 0 XP", 18, Color("#d8c4ee"))
	header_row.add_child(xp_label)
	header_row.add_child(_label("Уровень 1", 18, Color("#fff4e8")))

	var order_panel := _panel(root, Vector2(20, 96), Vector2(270, 230))
	var order_box := VBoxContainer.new()
	order_box.add_theme_constant_override("separation", 9)
	order_panel.add_child(order_box)
	order_title = _label("ЗАКАЗ №001", 16, Color("#f3d9a5"))
	order_box.add_child(order_title)
	order_box.add_child(_label("Лавандовый ягодный торт", 21))
	order_box.add_child(_label("Клиент: Элиза", 15, Color("#d8c4ee")))
	order_box.add_child(HSeparator.new())
	order_box.add_child(_label("Сложность: ★★☆☆☆", 15))
	progress_label = _label("Этап 1 из 5", 16, Color("#f3d9a5"))
	order_box.add_child(progress_label)
	ingredient_status = _label("Ингредиенты: мука • яйца • сахар", 14, Color("#e5d9cd"))
	order_box.add_child(ingredient_status)

	var hint_panel := _panel(root, Vector2(20, 340), Vector2(270, 150), Color(0.16, 0.11, 0.2, 0.92))
	var hint_box := VBoxContainer.new()
	hint_box.add_child(_label("ЗАДАНИЕ", 15, Color("#f3d9a5")))
	hint_label = _label("", 17)
	hint_box.add_child(hint_label)
	hint_panel.add_child(hint_box)

	var recipe_panel := _panel(root, Vector2(970, 96), Vector2(270, 410))
	var recipe_box := VBoxContainer.new()
	recipe_box.add_theme_constant_override("separation", 8)
	recipe_box.add_child(_label("СОЗДАЙ СВОЙ ТОРТ", 15, Color("#f3d9a5")))
	recipe_box.add_child(_label("Форма и размер", 14))
	shape_picker = OptionButton.new()
	for option in ["Классический круглый", "Компактный", "Высокий праздничный"]:
		shape_picker.add_item(option)
	shape_picker.item_selected.connect(_on_shape_selected)
	recipe_box.add_child(shape_picker)
	size_picker = OptionButton.new()
	for option in ["Стандарт", "Большой", "Мини"]:
		size_picker.add_item(option)
	size_picker.item_selected.connect(_on_size_selected)
	recipe_box.add_child(size_picker)
	recipe_box.add_child(_label("Цвет крема", 14))
	frosting_picker = OptionButton.new()
	for option in ["Лаванда", "Клубника", "Фисташка", "Ваниль", "Шоколад"]:
		frosting_picker.add_item(option)
	frosting_picker.item_selected.connect(_on_frosting_selected)
	recipe_box.add_child(frosting_picker)
	recipe_box.add_child(_label("Стиль украшений", 14))
	decor_picker = OptionButton.new()
	for option in ["Ягодный венок", "Цветы", "Жемчужины", "Минимализм"]:
		decor_picker.add_item(option)
	decor_picker.item_selected.connect(_on_decor_selected)
	recipe_box.add_child(decor_picker)
	recipe_box.add_child(_label("Начинка между коржами", 14))
	filling_picker = OptionButton.new()
	for option in ["Малина", "Клубника", "Черника", "Карамель", "Шоколад"]:
		filling_picker.add_item(option)
	filling_picker.item_selected.connect(_on_filling_selected)
	recipe_box.add_child(filling_picker)
	recipe_panel.add_child(recipe_box)

	var tools_panel := _panel(root, Vector2(970, 395), Vector2(270, 120), Color(0.16, 0.11, 0.2, 0.92))
	var tools_box := VBoxContainer.new()
	tools_box.add_child(_label("ИНСТРУМЕНТЫ", 15, Color("#f3d9a5")))
	tools_box.add_child(_label("Чаша   •   Миксер", 16))
	tools_box.add_child(_label("Духовка   •   Мешок", 16))
	tools_panel.add_child(tools_box)

	var footer := _panel(root, Vector2(300, 610), Vector2(670, 88), Color(0.16, 0.11, 0.2, 0.96))
	var footer_box := VBoxContainer.new()
	footer_box.add_theme_constant_override("separation", 6)
	stage_label = _label("", 16, Color("#f3d9a5"))
	footer_box.add_child(stage_label)
	action_button = Button.new()
	action_button.custom_minimum_size = Vector2(0, 42)
	action_button.text = "Продолжить"
	action_button.add_theme_font_size_override("font_size", 18)
	var button_style := StyleBoxFlat.new()
	button_style.bg_color = Color("#8d6ca7")
	button_style.set_corner_radius_all(10)
	action_button.add_theme_stylebox_override("normal", button_style)
	var hover_style := StyleBoxFlat.new()
	hover_style.bg_color = Color("#a98ac0")
	hover_style.set_corner_radius_all(10)
	action_button.add_theme_stylebox_override("hover", hover_style)
	action_button.pressed.connect(_on_action_pressed)
	footer_box.add_child(action_button)
	footer.add_child(footer_box)

	var camera_note := _label("КАМЕРА  •  Изометрический обзор", 13, Color("#fff4e8"))
	camera_note.position = Vector2(20, 680)
	root.add_child(camera_note)

func _update_interface() -> void:
	var current: Dictionary = STAGES[stage_index]
	stage_label.text = current["name"]
	hint_label.text = current["hint"]
	action_button.text = current["action"]
	progress_label.text = "Этап %d из 5" % [min(stage_index + 1, 5)]
	order_title.text = "ЗАКАЗ №%03d" % order_number
	coins_label.text = "Монеты: %d" % coins
	xp_label.text = "Опыт: %d XP" % experience
	if stage_index == 0:
		ingredient_status.text = "Ингредиенты: мука • яйца • сахар"
	elif stage_index == 1:
		ingredient_status.text = "Тесто готово • форма заполнена"
	elif stage_index == 2:
		ingredient_status.text = "Бисквит испечён • остужен"
	elif stage_index == 3:
		ingredient_status.text = "Лавандовый крем готов"
	elif stage_index == 4:
		ingredient_status.text = "Коржи собраны • можно украшать"
	else:
		ingredient_status.text = "Заказ сдан • награда начислена"

func _on_action_pressed() -> void:
	if stage_index == 5:
		stage_index = 0
		order_number += 1
		_reset_cake()
		_update_interface()
		return
	match stage_index:
		0:
			_sphere(self, 0.2, Vector3(-2.2, 1.35, -0.1), _material(Color("#e7c99e")))
		1:
			oven_glow.light_energy = 2.4
			_cylinder(self, 0.68, 0.68, 0.08, Vector3(0.55, 1.57, 0.65), _material(Color("#d6a86e")), "BakedCrust")
		2:
			cream_layer.scale = Vector3(1.0, 1.65, 1.0)
			cream_layer.position.y = 1.32
		3:
			_cylinder(self, 0.71, 0.71, 0.13, Vector3(0.55, 1.68, 0.65), _material(Color("#c8a2d8")), "TopCream")
		4:
			for i in range(7):
				var angle := TAU * float(i) / 7.0
				_sphere(cake_topping, 0.12, Vector3(0.55 + cos(angle) * 0.35, 1.83, 0.65 + sin(angle) * 0.35), _material(Color("#b52d60")))
			coins += 95
			experience += 50
			oven_glow.light_energy = 0.0
	stage_index += 1
	_update_interface()

func _reset_cake() -> void:
	for child in cake_topping.get_children():
		child.queue_free()
	for i in range(9):
		var angle := TAU * float(i) / 9.0
		_sphere(cake_topping, 0.105, Vector3(0.55 + cos(angle) * 0.47, 1.61, 0.65 + sin(angle) * 0.47), _material(Color("#a52c59")))
	_sphere(cake_topping, 0.13, Vector3(0.55, 1.64, 0.65), _material(Color("#c7a6d9")))
	cream_layer.scale = Vector3.ONE
	cream_layer.position.y = 1.31
	if decor_picker != null:
		_on_decor_selected(decor_picker.selected)

func _on_shape_selected(index: int) -> void:
	cake_height_factor = [1.0, 0.82, 1.35][clampi(index, 0, 2)]
	_apply_cake_dimensions()

func _on_size_selected(index: int) -> void:
	cake_radius_factor = [1.0, 1.18, 0.78][clampi(index, 0, 2)]
	_apply_cake_dimensions()

func _apply_cake_dimensions() -> void:
	for piece in [bottom_sponge, cream_layer, filling_layer, top_sponge]:
		var cylinder := piece.mesh as CylinderMesh
		if cylinder == null:
			continue
		var original_radius := 0.72
		if piece == top_sponge:
			original_radius = 0.69
		elif piece == filling_layer:
			original_radius = 0.715
		cylinder.top_radius = original_radius * cake_radius_factor
		cylinder.bottom_radius = original_radius * cake_radius_factor
		if piece == cream_layer:
			cylinder.height = 0.1 * cake_height_factor
		elif piece == filling_layer:
			cylinder.height = 0.055 * cake_height_factor
		else:
			cylinder.height = 0.18 * cake_height_factor
		if piece == bottom_sponge:
			piece.position.y = 1.17 * cake_height_factor
		elif piece == cream_layer:
			piece.position.y = 1.31 * cake_height_factor
		elif piece == filling_layer:
			piece.position.y = 1.405 * cake_height_factor
		else:
			piece.position.y = 1.45 * cake_height_factor
	for decoration in cake_topping.get_children():
		var offset := decoration.position - Vector3(0.55, 1.64, 0.65)
		decoration.position = Vector3(0.55 + offset.x * cake_radius_factor, (1.64 + offset.y) * cake_height_factor, 0.65 + offset.z * cake_radius_factor)

func _on_frosting_selected(index: int) -> void:
	var colors: Array[Color] = [Color("#c7a6d9"), Color("#ef9aa9"), Color("#a8bd91"), Color("#f4e8d8"), Color("#684536")]
	var chosen: Color = colors[clampi(index, 0, colors.size() - 1)]
	cream_layer.material_override = _material(chosen, 0.38)

func _on_decor_selected(index: int) -> void:
	for child in cake_topping.get_children():
		child.queue_free()
	var berry := _material(Color("#b52d60"), 0.32)
	var flower := _material(Color("#f4b7ce"), 0.3)
	var pearl := _material(Color("#f5e7d2"), 0.2, 0.12)
	if index == 0:
		for i in range(10):
			var angle := TAU * float(i) / 10.0
			_sphere(cake_topping, 0.105, Vector3(0.55 + cos(angle) * 0.48, 1.64, 0.65 + sin(angle) * 0.48), berry)
	elif index == 1:
		for i in range(6):
			var angle := TAU * float(i) / 6.0
			var p := Vector3(0.55 + cos(angle) * 0.42, 1.66, 0.65 + sin(angle) * 0.42)
			for j in range(5):
				var a := TAU * float(j) / 5.0
				_sphere(cake_topping, 0.065, p + Vector3(cos(a) * 0.09, 0.0, sin(a) * 0.09), flower)
			_sphere(cake_topping, 0.035, p, pearl)
	elif index == 2:
		for i in range(18):
			var angle := TAU * float(i) / 18.0
			_sphere(cake_topping, 0.055, Vector3(0.55 + cos(angle) * 0.49, 1.64, 0.65 + sin(angle) * 0.49), pearl)
	else:
		_sphere(cake_topping, 0.11, Vector3(0.55, 1.66, 0.65), berry)

func _on_filling_selected(index: int) -> void:
	var colors: Array[Color] = [Color("#a52c59"), Color("#e85d75"), Color("#465b9a"), Color("#bd7a36"), Color("#513329")]
	var chosen: Color = colors[clampi(index, 0, colors.size() - 1)]
	filling_layer.material_override = _material(chosen, 0.42)
