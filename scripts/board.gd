extends Node2D
class GridLayer:
	extends Node2D
	var board: Node = null

	func _draw() -> void:
		if board == null:
			return

		var board_pixel_size: Vector2 = Vector2(board.BOARD_SIZE * board.CELL_SIZE, board.BOARD_SIZE * board.CELL_SIZE)

		for x in range(board.BOARD_SIZE + 1):
			var px: float = x * board.CELL_SIZE
			draw_line(
				Vector2(px, 0),
				Vector2(px, board_pixel_size.y),
				Color.BLACK,
				1.0
			)

		for y in range(board.BOARD_SIZE + 1):
			var py: float = y * board.CELL_SIZE
			draw_line(
				Vector2(0, py),
				Vector2(board_pixel_size.x, py),
				Color.BLACK,
				1.0
			)

		if bool(board.obstacle_drag_active):
			var start_cell: Vector2i = board.obstacle_drag_start_cell
			var end_cell: Vector2i = board.obstacle_drag_end_cell

			var min_x: int = min(start_cell.x, end_cell.x)
			var max_x: int = max(start_cell.x, end_cell.x)
			var min_y: int = min(start_cell.y, end_cell.y)
			var max_y: int = max(start_cell.y, end_cell.y)

			var rect_pos: Vector2 = Vector2(min_x * board.CELL_SIZE, min_y * board.CELL_SIZE)
			var rect_size: Vector2 = Vector2((max_x - min_x + 1) * board.CELL_SIZE, (max_y - min_y + 1) * board.CELL_SIZE)
			var drag_rect: Rect2 = Rect2(rect_pos, rect_size)

			var fill_color: Color = Color(0.2, 0.5, 1.0, 0.18)
			var border_color: Color = Color(0.1, 0.35, 0.9, 0.9)

			if str(board.obstacle_drag_mode) == "remove":
				fill_color = Color(0.9, 0.2, 0.2, 0.18)
				border_color = Color(0.75, 0.1, 0.1, 0.9)

			draw_rect(drag_rect, fill_color, true)
			draw_rect(drag_rect, border_color, false, 2.0)
			
class HavchikLayer:
	extends Node2D
	var board: Node = null

	func _draw() -> void:
		if board == null:
			return

		for havchik in board.havchiks:
			if bool(havchik["removed"]):
				continue

			var cell: Vector2i = havchik["cell"]
			var center: Vector2 = board._cell_center_local(cell)
			var hunger_seconds: int = int(havchik["hunger_seconds"])
			var birth_order: int = int(havchik["birth_order"])
			var alive: bool = bool(havchik["alive"])
			var is_crowned: bool = bool(havchik.get("is_crowned", false))

			var body_color: Color = board._get_havchik_color(hunger_seconds, alive, is_crowned)
			var last_dir: Vector2i = havchik["last_dir"]
			var facing_angle: float = board._dir_to_angle(last_dir)
			var mouth_open: float = board._get_havchik_mouth_angle(havchik)

			draw_circle(center, board.HAVCHIK_RADIUS, body_color)
			draw_arc(center, board.HAVCHIK_RADIUS, 0.0, TAU, 36, Color.BLACK, 1.0)

			var half_mouth_rad: float = deg_to_rad(mouth_open / 2.0)
			var p1: Vector2 = center + Vector2.RIGHT.rotated(facing_angle - half_mouth_rad) * board.HAVCHIK_RADIUS
			var p2: Vector2 = center + Vector2.RIGHT.rotated(facing_angle + half_mouth_rad) * board.HAVCHIK_RADIUS

			draw_colored_polygon(
				PackedVector2Array([center, p1, p2]),
				board.GROUND_COLOR
			)

			if is_crowned and alive:
				_draw_crown_badge(center)

			if birth_order == board.selected_havchik_birth_order and alive:
				draw_arc(center, board.HAVCHIK_RADIUS + 3.0, 0.0, TAU, 36, board.FOCUS_COLOR, 2.0)

		if board.game_over:
			var font: Font = ThemeDB.fallback_font
			var text: String = "ИГРА ОКОНЧЕНА"
			var font_size: int = 26

			var board_pixel_size: Vector2 = Vector2(board.BOARD_SIZE * board.CELL_SIZE, board.BOARD_SIZE * board.CELL_SIZE)
			draw_rect(
				Rect2(Vector2.ZERO, board_pixel_size),
				Color(0.0, 0.0, 0.0, 0.18),
				true
			)

			var text_size: Vector2 = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
			var ascent: float = font.get_ascent(font_size)
			var text_pos: Vector2 = Vector2(
				max(10.0, board_pixel_size.x / 2.0 - text_size.x / 2.0),
				board_pixel_size.y / 2.0 + ascent / 2.0
			)

			draw_string(
				font,
				text_pos,
				text,
				HORIZONTAL_ALIGNMENT_LEFT,
				-1,
				font_size,
				Color.RED
			)

	func _draw_crown_badge(center: Vector2) -> void:
		var badge_radius: float = board.HAVCHIK_RADIUS * 0.42
		var badge_color: Color = Color(1.0, 0.9, 0.22)
		var crown_color: Color = Color(0.55, 0.36, 0.08)

		draw_circle(center, badge_radius, badge_color)
		draw_arc(center, badge_radius, 0.0, TAU, 24, Color.BLACK, 1.0)

		var top_y: float = center.y - badge_radius * 0.44
		var peak_y: float = center.y - badge_radius * 0.84
		var base_y: float = center.y + badge_radius * 0.56
		var left_x: float = center.x - badge_radius * 0.78
		var right_x: float = center.x + badge_radius * 0.78
		var left_peak_x: float = center.x - badge_radius * 0.42
		var right_peak_x: float = center.x + badge_radius * 0.42

		draw_colored_polygon(
			PackedVector2Array([
				Vector2(left_x, top_y),
				Vector2(left_peak_x, peak_y),
				Vector2(center.x, top_y - badge_radius * 0.25),
				Vector2(right_peak_x, peak_y),
				Vector2(right_x, top_y),
				Vector2(right_x, base_y),
				Vector2(left_x, base_y)
			]),
			crown_color
		)
		draw_line(Vector2(left_x, base_y), Vector2(right_x, base_y), Color.BLACK, 1.0)


const TILE_PIXEL_SIZE: int = 24
const CELL_SIZE: int = 24
const BOARD_SIZE: int = 24

const TILE_SOURCE_ID: int = 0
const GROUND_ATLAS: Vector2i = Vector2i(0, 0)
const STONE_ATLAS: Vector2i = Vector2i(1, 0)
const OBSTACLE_ATLAS: Vector2i = Vector2i(2, 0)

const DEFAULT_STONE_WAVE_DELAY: int = 5
const DEFAULT_HAVCHIK_LIFE_SECONDS: int = 40
const HAVCHIK_DEAD_VISIBLE_TIME: int = 1
const HAVCHIK_BIRTH_DELAY: int = 15
const ALLOW_HAVCHIK_BIRTH_ON_STONE: bool = true
const ALLOW_STONE_SPAWN_BEHIND_OBSTACLE: bool = true
const STONE_SPAWN_MAX_DISTANCE: int = 2
const HAVCHIK_INITIAL_AUTO_SEARCH_DELAY: int = 3
const AUTO_TARGET_CANDIDATE_LIMIT: int = 8
const AUTO_PATH_ATTEMPT_LIMIT: int = 12
const AUTO_SEARCH_RETRY_SECONDS: int = 2
const LEVEL_1_ID: int = 1
const LEVEL_1_MAX_DURATION_SECONDS: int = 300
const POINTER_TAP_THRESHOLD_PIXELS: float = 10.0
const RECORDS_FILE_RES_PATH: String = "res://records.txt"
const RECORDS_FILE_USER_PATH: String = "user://records.txt"

const HAVCHIK_RADIUS: float = 9.5
const GROUND_COLOR: Color = Color(0.84, 0.71, 0.48)
const FOCUS_COLOR: Color = Color(0.2, 0.7, 1.0)

const BOARD_MARGIN_TOP: int = 70
const BOARD_MARGIN_SIDE: int = 20

const SCORE_PANEL_WIDTH: int = 220
const SCORE_PANEL_HEIGHT: int = 180
const SCORE_PANEL_GAP: int = 20
const RECORD_PANEL_WIDTH: int = 220
const RECORD_PANEL_HEIGHT: int = 165
const RECORD_PANEL_GAP: int = 20

const NEIGHBOR_OFFSETS: Array[Vector2i] = [
	Vector2i(-1, -1),
	Vector2i(0, -1),
	Vector2i(1, -1),
	Vector2i(-1, 0),
	Vector2i(1, 0),
	Vector2i(-1, 1),
	Vector2i(0, 1),
	Vector2i(1, 1)
]

const HAVCHIK_START_CELL: Vector2i = Vector2i(0, 0)

@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var obstacle_layer: TileMapLayer = $ObstacleLayer
@onready var stone_layer: TileMapLayer = $StoneLayer

var grid_layer: GridLayer
var havchik_layer: HavchikLayer

var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var applied_stone_wave_delay: int = DEFAULT_STONE_WAVE_DELAY
var applied_havchik_life_seconds: int = DEFAULT_HAVCHIK_LIFE_SECONDS

var stones: Array = []
var stone_index_by_birth: Dictionary = {}
var stone_cells: Dictionary = {}
var next_stone_birth_order: int = 0

var havchiks: Array = []
var havchik_index_by_birth: Dictionary = {}
var havchik_cells: Dictionary = {}
var next_havchik_birth_order: int = 0
var selected_havchik_birth_order: int = -1
var obstacle_drag_active: bool = false
var obstacle_drag_start_cell: Vector2i = Vector2i(-1, -1)
var obstacle_drag_end_cell: Vector2i = Vector2i(-1, -1)
var obstacle_drag_mode: String = ""
var pointer_active: bool = false
var pointer_is_obstacle_drag: bool = false
var pointer_havchik_birth_order: int = -1
var pointer_press_pos: Vector2 = Vector2.ZERO

var obstacle_cells: Dictionary = {}

var simulation_time: int = 0
var game_over: bool = false
var game_active: bool = false
var simulation_run_id: int = 0

var ui_layer: CanvasLayer
var top_bar: HBoxContainer
var new_game_button: Button

var setup_panel: PanelContainer
var setup_life_spinbox: SpinBox
var setup_stone_wave_spinbox: SpinBox
var setup_apply_button: Button

var score_panel: PanelContainer
var level_label: Label
var stones_label: Label
var havchiks_label: Label
var score_now_label: Label
var score_max_label: Label
var time_label: Label
var status_label: Label

var records_panel: PanelContainer
var records_title_label: Label
var record_1_label: Label
var record_2_label: Label
var record_3_label: Label
var records_max_label: Label

var current_level: int = LEVEL_1_ID
var current_score: int = 0
var max_score: int = 0
var max_havchiks_reached: int = 0
var max_havchiks_hold_seconds: int = 0
var max_havchik_time_value: int = 0
var game_over_reason: String = ""
var records_history: Array[Dictionary] = []
var crowned_havchik_birth_order: int = -1

func _normalize_tile_layers() -> void:
	if ground_layer.tile_set == null:
		push_error("GroundLayer has no TileSet")
		return

	var shared_tileset: TileSet = ground_layer.tile_set
	shared_tileset.tile_size = Vector2i(CELL_SIZE, CELL_SIZE)

	stone_layer.tile_set = shared_tileset
	obstacle_layer.tile_set = shared_tileset

	ground_layer.position = Vector2.ZERO
	stone_layer.position = Vector2.ZERO
	obstacle_layer.position = Vector2.ZERO

	ground_layer.scale = Vector2.ONE
	stone_layer.scale = Vector2.ONE
	obstacle_layer.scale = Vector2.ONE
	
func _ready() -> void:
	rng.randomize()
	_create_runtime_layers()
	_normalize_tile_layers()
	_ensure_ui()
	_load_records_history()
	_refresh_score_ui()

	get_viewport().size_changed.connect(_on_viewport_resized)

	_sync_layout()
	_open_setup_panel()


func _create_runtime_layers() -> void:
	grid_layer = GridLayer.new()
	grid_layer.board = self
	grid_layer.z_index = -1
	add_child(grid_layer)

	havchik_layer = HavchikLayer.new()
	havchik_layer.board = self
	havchik_layer.z_index = 10
	add_child(havchik_layer)

	ground_layer.z_index = -2
	obstacle_layer.z_index = 0
	stone_layer.z_index = 1


func _ensure_ui() -> void:
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)

	top_bar = HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 8)
	ui_layer.add_child(top_bar)

	new_game_button = Button.new()
	new_game_button.text = "Новая игра"
	new_game_button.custom_minimum_size = Vector2(130, 36)
	new_game_button.pressed.connect(_on_new_game_pressed)
	top_bar.add_child(new_game_button)

	score_panel = PanelContainer.new()
	ui_layer.add_child(score_panel)

	var score_vbox: VBoxContainer = VBoxContainer.new()
	score_vbox.add_theme_constant_override("separation", 5)
	score_panel.add_child(score_vbox)

	level_label = Label.new()
	score_vbox.add_child(level_label)

	stones_label = Label.new()
	score_vbox.add_child(stones_label)

	havchiks_label = Label.new()
	score_vbox.add_child(havchiks_label)

	score_now_label = Label.new()
	score_vbox.add_child(score_now_label)

	score_max_label = Label.new()
	score_vbox.add_child(score_max_label)

	time_label = Label.new()
	score_vbox.add_child(time_label)

	status_label = Label.new()
	score_vbox.add_child(status_label)

	records_panel = PanelContainer.new()
	ui_layer.add_child(records_panel)

	var records_vbox: VBoxContainer = VBoxContainer.new()
	records_vbox.add_theme_constant_override("separation", 4)
	records_panel.add_child(records_vbox)

	records_title_label = Label.new()
	records_vbox.add_child(records_title_label)

	record_1_label = Label.new()
	records_vbox.add_child(record_1_label)

	record_2_label = Label.new()
	records_vbox.add_child(record_2_label)

	record_3_label = Label.new()
	records_vbox.add_child(record_3_label)

	records_max_label = Label.new()
	records_vbox.add_child(records_max_label)

	setup_panel = PanelContainer.new()
	setup_panel.visible = false
	ui_layer.add_child(setup_panel)

	var setup_vbox: VBoxContainer = VBoxContainer.new()
	setup_vbox.add_theme_constant_override("separation", 10)
	setup_panel.add_child(setup_vbox)

	var setup_title: Label = Label.new()
	setup_title.text = "Параметры новой игры"
	setup_vbox.add_child(setup_title)

	var life_row: HBoxContainer = HBoxContainer.new()
	life_row.add_theme_constant_override("separation", 8)
	setup_vbox.add_child(life_row)

	var life_label: Label = Label.new()
	life_label.text = "Жизнь Хавчика:"
	life_row.add_child(life_label)

	setup_life_spinbox = SpinBox.new()
	setup_life_spinbox.min_value = 5
	setup_life_spinbox.max_value = 300
	setup_life_spinbox.step = 1
	setup_life_spinbox.value = DEFAULT_HAVCHIK_LIFE_SECONDS
	setup_life_spinbox.custom_minimum_size = Vector2(110, 36)
	life_row.add_child(setup_life_spinbox)

	var stone_row: HBoxContainer = HBoxContainer.new()
	stone_row.add_theme_constant_override("separation", 8)
	setup_vbox.add_child(stone_row)

	var stone_label: Label = Label.new()
	stone_label.text = "Появление камней:"
	stone_row.add_child(stone_label)

	setup_stone_wave_spinbox = SpinBox.new()
	setup_stone_wave_spinbox.min_value = 1
	setup_stone_wave_spinbox.max_value = 60
	setup_stone_wave_spinbox.step = 1
	setup_stone_wave_spinbox.value = DEFAULT_STONE_WAVE_DELAY
	setup_stone_wave_spinbox.custom_minimum_size = Vector2(110, 36)
	stone_row.add_child(setup_stone_wave_spinbox)

	setup_apply_button = Button.new()
	setup_apply_button.text = "Применить"
	setup_apply_button.custom_minimum_size = Vector2(120, 38)
	setup_apply_button.pressed.connect(_on_setup_apply_pressed)
	setup_vbox.add_child(setup_apply_button)

	_refresh_score_ui()


func _on_viewport_resized() -> void:
	_sync_layout()
	_request_redraw()


func _sync_layout() -> void:
	position = _board_screen_origin().round()
	var viewport_size: Vector2 = get_viewport_rect().size

	if top_bar != null:
		top_bar.position = Vector2(20, 20)

	if setup_panel != null:
		setup_panel.position = Vector2(
			max(20.0, viewport_size.x / 2.0 - 180.0),
			80.0
		)
		setup_panel.size = Vector2(360, 180)

	if score_panel != null:
		score_panel.position = Vector2(
			max(20.0, viewport_size.x - SCORE_PANEL_WIDTH - SCORE_PANEL_GAP),
			20.0
		)
		score_panel.size = Vector2(SCORE_PANEL_WIDTH, SCORE_PANEL_HEIGHT)

	if records_panel != null:
		var records_top_y: float = max(80.0, position.y + 40.0)
		records_panel.position = Vector2(
			max(20.0, position.x - RECORD_PANEL_WIDTH - RECORD_PANEL_GAP),
			records_top_y
		)
		records_panel.size = Vector2(RECORD_PANEL_WIDTH, RECORD_PANEL_HEIGHT)

	ground_layer.position = Vector2.ZERO
	obstacle_layer.position = Vector2.ZERO
	stone_layer.position = Vector2.ZERO

	ground_layer.scale = Vector2.ONE
	obstacle_layer.scale = Vector2.ONE
	stone_layer.scale = Vector2.ONE

	ground_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	obstacle_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stone_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	if grid_layer != null:
		grid_layer.queue_redraw()
	if havchik_layer != null:
		havchik_layer.queue_redraw()


func _board_screen_origin() -> Vector2:
	var board_pixel_size: Vector2 = Vector2(BOARD_SIZE * CELL_SIZE, BOARD_SIZE * CELL_SIZE)
	var viewport_size: Vector2 = get_viewport_rect().size

	var centered_x: float = (viewport_size.x - board_pixel_size.x) / 2.0
	var centered_y: float = (viewport_size.y - board_pixel_size.y) / 2.0
	var max_x: float = max(0.0, viewport_size.x - board_pixel_size.x)
	var max_y: float = max(0.0, viewport_size.y - board_pixel_size.y)
	var preferred_x: float = max(BOARD_MARGIN_SIDE, centered_x)
	var preferred_y: float = max(BOARD_MARGIN_TOP, centered_y)
	var x: float = clamp(preferred_x, 0.0, max_x)
	var y: float = clamp(preferred_y, 0.0, max_y)

	return Vector2(x, y)


func _on_new_game_pressed() -> void:
	_open_setup_panel()


func _open_setup_panel() -> void:
	simulation_run_id += 1
	game_active = false
	game_over = false
	game_over_reason = ""
	obstacle_drag_active = false
	obstacle_drag_mode = ""
	pointer_active = false
	pointer_is_obstacle_drag = false
	pointer_havchik_birth_order = -1
	selected_havchik_birth_order = -1

	setup_life_spinbox.value = applied_havchik_life_seconds
	setup_stone_wave_spinbox.value = applied_stone_wave_delay
	setup_panel.visible = true

	_refresh_score_ui()
	_request_redraw()


func _on_setup_apply_pressed() -> void:
	applied_havchik_life_seconds = int(setup_life_spinbox.value)
	applied_stone_wave_delay = int(setup_stone_wave_spinbox.value)

	setup_panel.visible = false
	_begin_new_game()


func _begin_new_game() -> void:
	simulation_run_id += 1
	var local_run_id: int = simulation_run_id

	_reset_game_state()
	_initialize_new_game_state()

	game_active = true
	game_over = false
	game_over_reason = ""

	_recalculate_score()
	_refresh_score_ui()

	_request_redraw()
	_simulation_loop(local_run_id)


func _reset_game_state() -> void:
	stones.clear()
	stone_index_by_birth.clear()
	stone_cells.clear()
	next_stone_birth_order = 0

	havchiks.clear()
	havchik_index_by_birth.clear()
	havchik_cells.clear()
	next_havchik_birth_order = 0
	crowned_havchik_birth_order = -1
	selected_havchik_birth_order = -1
	obstacle_drag_active = false
	obstacle_drag_start_cell = Vector2i(-1, -1)
	obstacle_drag_end_cell = Vector2i(-1, -1)
	obstacle_drag_mode = ""
	pointer_active = false
	pointer_is_obstacle_drag = false
	pointer_havchik_birth_order = -1

	obstacle_cells.clear()
	simulation_time = 0
	current_score = 0
	max_score = 0
	max_havchiks_reached = 0
	max_havchiks_hold_seconds = 0
	max_havchik_time_value = 0

	ground_layer.clear()
	stone_layer.clear()
	obstacle_layer.clear()

	_fill_ground_layer()


func _initialize_new_game_state() -> void:
	_add_center_stone()
	_add_initial_havchik()
	_recalculate_score()
	_refresh_score_ui()


func _fill_ground_layer() -> void:
	for y in range(BOARD_SIZE):
		for x in range(BOARD_SIZE):
			ground_layer.set_cell(Vector2i(x, y), TILE_SOURCE_ID, GROUND_ATLAS)


func _simulation_loop(local_run_id: int) -> void:
	while local_run_id == simulation_run_id and game_active:
		await get_tree().create_timer(1.0).timeout

		if local_run_id != simulation_run_id or not game_active:
			return

		if game_over:
			if _has_pending_dead_cleanup():
				_update_dead_havchik_cleanup_only()
				_refresh_score_ui()
				_request_redraw()
				continue
			return

		simulation_time += 1

		if applied_stone_wave_delay > 0 and simulation_time % applied_stone_wave_delay == 0:
			_spawn_stone_wave()

		_process_havchiks_for_one_second()
		_spawn_havchik_births()
		_recalculate_score(true)

		var finish_reason: String = _get_level_finish_reason()
		if not finish_reason.is_empty():
			_finish_level(finish_reason)
			return

		_refresh_score_ui()
		_request_redraw()


func _request_redraw() -> void:
	if grid_layer != null:
		grid_layer.queue_redraw()
	if havchik_layer != null:
		havchik_layer.queue_redraw()


func _has_pending_dead_cleanup() -> bool:
	for havchik in havchiks:
		if not bool(havchik["alive"]) and not bool(havchik["removed"]):
			return true
	return false


func _add_center_stone() -> void:
	var center_cell: Vector2i = Vector2i(int(BOARD_SIZE / 2), int(BOARD_SIZE / 2))
	_create_stone(center_cell, "1_0")


func _create_stone(cell: Vector2i, stone_id: String) -> void:
	var stone := {
		"cell": cell,
		"id": stone_id,
		"birth_order": next_stone_birth_order,
		"children_count": 0,
		"alive": true
	}

	var index: int = stones.size()
	stones.append(stone)
	stone_index_by_birth[next_stone_birth_order] = index
	stone_cells[cell] = next_stone_birth_order
	next_stone_birth_order += 1

	stone_layer.set_cell(cell, TILE_SOURCE_ID, STONE_ATLAS)


func _remove_stone_at_cell(cell: Vector2i) -> void:
	if not stone_cells.has(cell):
		return

	var birth_order: int = int(stone_cells[cell])
	var index: int = int(stone_index_by_birth[birth_order])
	var stone: Dictionary = stones[index]

	stone["alive"] = false
	stones[index] = stone
	stone_cells.erase(cell)

	stone_layer.erase_cell(cell)


func _spawn_stone_wave() -> void:
	var planned_targets: Dictionary = {}
	var claimed_cells: Dictionary = {}

	for stone in stones:
		if not bool(stone["alive"]):
			continue

		var stone_cell: Vector2i = stone["cell"]
		var birth_order: int = int(stone["birth_order"])
		var empty_neighbors: Array[Vector2i] = _get_empty_neighbors_for_stone(stone_cell)

		if empty_neighbors.is_empty():
			continue

		var shuffled_neighbors: Array = empty_neighbors.duplicate()
		shuffled_neighbors.shuffle()
		var target_cell: Vector2i = Vector2i(-1, -1)

		for candidate_any in shuffled_neighbors:
			var candidate: Vector2i = candidate_any
			if claimed_cells.has(candidate):
				continue
			target_cell = candidate
			break

		if target_cell == Vector2i(-1, -1):
			continue

		claimed_cells[target_cell] = true
		planned_targets[birth_order] = target_cell

	for stone in stones:
		if not bool(stone["alive"]):
			continue

		var parent_birth_order: int = int(stone["birth_order"])

		if not planned_targets.has(parent_birth_order):
			continue

		var target_cell: Vector2i = planned_targets[parent_birth_order]
		if not _is_free_for_stone_spawn(target_cell):
			continue
		var parent_index: int = int(stone_index_by_birth[parent_birth_order])
		var parent: Dictionary = stones[parent_index]

		parent["children_count"] = int(parent["children_count"]) + 1
		var child_id: String = _make_stone_child_id(parent)

		stones[parent_index] = parent
		_create_stone(target_cell, child_id)


func _make_stone_child_id(parent: Dictionary) -> String:
	var parent_id: String = str(parent["id"])
	var child_number: int = int(parent["children_count"])

	if parent_id == "1_0":
		return "1_" + str(child_number)

	return parent_id + "_" + str(child_number)


func _get_empty_neighbors_for_stone(cell: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	var seen: Dictionary = {}

	for offset in NEIGHBOR_OFFSETS:
		var candidate: Vector2i = _find_stone_spawn_candidate_in_direction(cell, offset)
		if candidate == Vector2i(-1, -1):
			continue
		if seen.has(candidate):
			continue
		result.append(candidate)
		seen[candidate] = true

	return result


func _find_stone_spawn_candidate_in_direction(origin_cell: Vector2i, direction: Vector2i) -> Vector2i:
	var step_1: Vector2i = origin_cell + direction

	if not _is_inside_board(step_1):
		return Vector2i(-1, -1)
	if _is_free_for_stone_spawn(step_1):
		return step_1
	if not ALLOW_STONE_SPAWN_BEHIND_OBSTACLE:
		return Vector2i(-1, -1)
	if not _can_skip_first_cell_for_stone_spawn(step_1):
		return Vector2i(-1, -1)
	if STONE_SPAWN_MAX_DISTANCE < 2:
		return Vector2i(-1, -1)

	var step_2: Vector2i = origin_cell + direction * 2
	if not _is_inside_board(step_2):
		return Vector2i(-1, -1)
	if _is_free_for_stone_spawn(step_2):
		return step_2

	return Vector2i(-1, -1)


func _is_free_for_stone_spawn(cell: Vector2i) -> bool:
	return (
		not stone_cells.has(cell)
		and not havchik_cells.has(cell)
		and not obstacle_cells.has(cell)
	)


func _can_skip_first_cell_for_stone_spawn(cell: Vector2i) -> bool:
	return obstacle_cells.has(cell) or havchik_cells.has(cell)


func _find_best_adjacent_stone(cell: Vector2i, moving_havchik_birth_order: int) -> Vector2i:
	var best_cell: Vector2i = Vector2i(-1, -1)
	var best_birth_order: int = 999999999

	for offset in NEIGHBOR_OFFSETS:
		var neighbor: Vector2i = cell + offset

		if not _is_inside_board(neighbor):
			continue
		if not stone_cells.has(neighbor):
			continue
		if havchik_cells.has(neighbor) and int(havchik_cells[neighbor]) != moving_havchik_birth_order:
			continue

		var stone_birth_order: int = int(stone_cells[neighbor])

		if stone_birth_order < best_birth_order:
			best_birth_order = stone_birth_order
			best_cell = neighbor

	return best_cell


func _find_path_to_nearest_stone(start: Vector2i, moving_havchik_birth_order: int) -> Dictionary:
	var candidates: Array = _get_sorted_stone_candidates(start)

	if candidates.is_empty():
		return {
			"found": false,
			"path": [],
			"target_cell": Vector2i(-1, -1)
		}

	var attempt_limit: int = min(AUTO_PATH_ATTEMPT_LIMIT, candidates.size())
	attempt_limit = max(attempt_limit, min(AUTO_TARGET_CANDIDATE_LIMIT, candidates.size()))

	for idx in range(attempt_limit):
		var stone_cell: Vector2i = candidates[idx]["cell"]

		if start == stone_cell:
			return {
				"found": true,
				"path": [],
				"target_cell": stone_cell
			}

		var path: Array[Vector2i] = _find_shortest_path(
			start,
			stone_cell,
			moving_havchik_birth_order,
			true
		)

		if not path.is_empty():
			return {
				"found": true,
				"path": path,
				"target_cell": stone_cell
			}

	return {
		"found": false,
		"path": [],
		"target_cell": Vector2i(-1, -1)
	}


func _get_sorted_stone_candidates(start: Vector2i) -> Array:
	var candidates: Array = []

	for cell_key in stone_cells.keys():
		var stone_cell: Vector2i = cell_key
		var birth: int = int(stone_cells[stone_cell])
		var dist: int = _chebyshev_distance(start, stone_cell)

		var candidate := {
			"cell": stone_cell,
			"birth": birth,
			"dist": dist
		}

		candidates.append(candidate)

	candidates.sort_custom(_stone_candidate_before)

	return candidates


func _stone_candidate_before(a: Dictionary, b: Dictionary) -> bool:
	var a_dist: int = int(a["dist"])
	var b_dist: int = int(b["dist"])

	if a_dist == b_dist:
		return int(a["birth"]) < int(b["birth"])
	return a_dist < b_dist


func _chebyshev_distance(a: Vector2i, b: Vector2i) -> int:
	return max(abs(a.x - b.x), abs(a.y - b.y))


func _toggle_obstacle(cell: Vector2i) -> void:
	if obstacle_cells.has(cell):
		obstacle_cells.erase(cell)
		obstacle_layer.erase_cell(cell)
		return

	if _can_place_obstacle(cell):
		if stone_cells.has(cell):
			_remove_stone_at_cell(cell)
		obstacle_cells[cell] = true
		obstacle_layer.set_cell(cell, TILE_SOURCE_ID, OBSTACLE_ATLAS)


func _place_obstacle(cell: Vector2i) -> void:
	if not _can_place_obstacle(cell):
		return

	if stone_cells.has(cell):
		_remove_stone_at_cell(cell)

	obstacle_cells[cell] = true
	obstacle_layer.set_cell(cell, TILE_SOURCE_ID, OBSTACLE_ATLAS)


func _remove_obstacle(cell: Vector2i) -> void:
	if not obstacle_cells.has(cell):
		return

	obstacle_cells.erase(cell)
	obstacle_layer.erase_cell(cell)


func _begin_obstacle_drag(mouse_pos: Vector2) -> void:
	var cell: Vector2i = _mouse_to_cell(mouse_pos)
	if not _is_inside_board(cell):
		obstacle_drag_active = false
		obstacle_drag_mode = ""
		return

	obstacle_drag_active = true
	obstacle_drag_mode = "remove" if obstacle_cells.has(cell) else "place"
	obstacle_drag_start_cell = cell
	obstacle_drag_end_cell = cell
	_request_redraw()


func _update_obstacle_drag(mouse_pos: Vector2) -> void:
	if not obstacle_drag_active:
		return

	var cell: Vector2i = _mouse_to_cell(mouse_pos)
	if not _is_inside_board(cell):
		return

	if cell == obstacle_drag_end_cell:
		return

	obstacle_drag_end_cell = cell
	_request_redraw()


func _apply_obstacle_drag_selection() -> void:
	if not obstacle_drag_active:
		return

	var min_x: int = min(obstacle_drag_start_cell.x, obstacle_drag_end_cell.x)
	var max_x: int = max(obstacle_drag_start_cell.x, obstacle_drag_end_cell.x)
	var min_y: int = min(obstacle_drag_start_cell.y, obstacle_drag_end_cell.y)
	var max_y: int = max(obstacle_drag_start_cell.y, obstacle_drag_end_cell.y)

	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var cell: Vector2i = Vector2i(x, y)
			if obstacle_drag_mode == "remove":
				_remove_obstacle(cell)
			else:
				_place_obstacle(cell)

	_recalculate_score()
	_refresh_score_ui()


func _finish_obstacle_drag(mouse_pos: Vector2) -> void:
	if not obstacle_drag_active:
		return

	var release_cell: Vector2i = _mouse_to_cell(mouse_pos)
	if _is_inside_board(release_cell):
		obstacle_drag_end_cell = release_cell

	_apply_obstacle_drag_selection()

	obstacle_drag_active = false
	obstacle_drag_start_cell = Vector2i(-1, -1)
	obstacle_drag_end_cell = Vector2i(-1, -1)
	obstacle_drag_mode = ""
	_request_redraw()


func _can_place_obstacle(cell: Vector2i) -> bool:
	if havchik_cells.has(cell):
		return false
	if obstacle_cells.has(cell):
		return false
	return true


func _add_initial_havchik() -> void:
	var start_cell: Vector2i = HAVCHIK_START_CELL

	if stone_cells.has(start_cell) or havchik_cells.has(start_cell) or obstacle_cells.has(start_cell):
		start_cell = _find_first_free_cell()

	_create_havchik(start_cell, "H1_0", true)
	crowned_havchik_birth_order = 0


func _create_havchik(cell: Vector2i, havchik_id: String, is_crowned: bool = false) -> void:
	var havchik := {
		"cell": cell,
		"id": havchik_id,
		"birth_order": next_havchik_birth_order,
		"children_count": 0,
		"spawn_intervals_done": 0,
		"age_seconds": 0,
		"hunger_seconds": 0,
		"path": [],
		"has_target": false,
		"target_cell": Vector2i(-1, -1),
		"pending_eat": false,
		"last_dir": Vector2i(1, 0),
		"alive": true,
		"dead_seconds": 0,
		"removed": false,
		"movement_mode": "idle",
		"next_auto_search_time": 0,
		"is_crowned": is_crowned
	}

	var index: int = havchiks.size()
	havchiks.append(havchik)
	havchik_index_by_birth[next_havchik_birth_order] = index
	havchik_cells[cell] = next_havchik_birth_order
	next_havchik_birth_order += 1


func _process_havchiks_for_one_second() -> void:
	for i in range(havchiks.size()):
		var havchik: Dictionary = havchiks[i]

		if not bool(havchik["alive"]):
			if not bool(havchik["removed"]):
				havchik["dead_seconds"] = int(havchik["dead_seconds"]) + 1
				if int(havchik["dead_seconds"]) >= HAVCHIK_DEAD_VISIBLE_TIME:
					havchik["removed"] = true

			havchiks[i] = havchik
			continue

		var ate_this_tick: bool = false
		havchik["age_seconds"] = int(havchik["age_seconds"]) + 1

		# If a havchik is standing on a stone (possible in test mode), eat it immediately.
		var standing_cell: Vector2i = havchik["cell"]
		if stone_cells.has(standing_cell):
			_remove_stone_at_cell(standing_cell)
			ate_this_tick = true

		var required_auto_delay: int = 0
		if int(havchik["birth_order"]) == 0:
			required_auto_delay = HAVCHIK_INITIAL_AUTO_SEARCH_DELAY

		if bool(havchik["pending_eat"]):
			var current_cell: Vector2i = havchik["cell"]

			if stone_cells.has(current_cell):
				_remove_stone_at_cell(current_cell)
				ate_this_tick = true

			havchik["pending_eat"] = false
			havchik["movement_mode"] = "idle"

		else:
			var manual_active: bool = (
				str(havchik["movement_mode"]) == "manual"
				and not _path_is_empty(havchik)
			)
			var adjacent_stone: Vector2i = Vector2i(-1, -1)

			if not manual_active:
				adjacent_stone = _find_best_adjacent_stone(
					havchik["cell"],
					int(havchik["birth_order"])
				)
				if adjacent_stone != Vector2i(-1, -1):
					havchik["path"] = [adjacent_stone]
					havchik["has_target"] = true
					havchik["target_cell"] = adjacent_stone
					havchik["movement_mode"] = "eat"

			if (
				not manual_active
				and not bool(havchik["pending_eat"])
				and _path_is_empty(havchik)
				and adjacent_stone == Vector2i(-1, -1)
				and _can_attempt_auto_search(havchik, required_auto_delay)
			):
				var auto_info: Dictionary = _find_path_to_nearest_stone(
					havchik["cell"],
					int(havchik["birth_order"])
				)
				var auto_found: bool = bool(auto_info["found"])

				if auto_found:
					havchik["path"] = auto_info["path"]
					havchik["has_target"] = true
					havchik["target_cell"] = auto_info["target_cell"]
					havchik["movement_mode"] = "auto"
				else:
					havchik["path"] = []
					havchik["has_target"] = false
					havchik["target_cell"] = Vector2i(-1, -1)
					havchik["movement_mode"] = "idle"

				_schedule_next_auto_search(havchik, auto_found)

			if not _path_is_empty(havchik):
				var path: Array = havchik["path"]
				var next_cell: Vector2i = path[0]
				var movement_mode: String = str(havchik["movement_mode"])

				if _cell_blocked_for_havchik(next_cell, int(havchik["birth_order"])):
					if movement_mode == "manual":
						var target_cell: Vector2i = havchik["target_cell"]
						var new_path: Array[Vector2i] = _find_shortest_path(
							havchik["cell"],
							target_cell,
							int(havchik["birth_order"]),
							true
						)

						if new_path.is_empty():
							havchik["path"] = []
							havchik["has_target"] = false
							havchik["target_cell"] = Vector2i(-1, -1)
							havchik["movement_mode"] = "idle"
						else:
							havchik["path"] = new_path
					else:
						if _can_attempt_auto_search(havchik, required_auto_delay):
							var auto_info_blocked: Dictionary = _find_path_to_nearest_stone(
								havchik["cell"],
								int(havchik["birth_order"])
							)
							var blocked_found: bool = bool(auto_info_blocked["found"])

							if blocked_found:
								havchik["path"] = auto_info_blocked["path"]
								havchik["has_target"] = true
								havchik["target_cell"] = auto_info_blocked["target_cell"]
								havchik["movement_mode"] = "auto"
							else:
								havchik["path"] = []
								havchik["has_target"] = false
								havchik["target_cell"] = Vector2i(-1, -1)
								havchik["movement_mode"] = "idle"

							_schedule_next_auto_search(havchik, blocked_found)
						else:
							havchik["path"] = []
							havchik["has_target"] = false
							havchik["target_cell"] = Vector2i(-1, -1)
							havchik["movement_mode"] = "idle"
				else:
					var old_cell: Vector2i = havchik["cell"]
					var move_dir: Vector2i = next_cell - old_cell

					path.remove_at(0)
					havchik["path"] = path
					havchik["cell"] = next_cell
					havchik["last_dir"] = move_dir

					if havchik_cells.has(old_cell) and int(havchik_cells[old_cell]) == int(havchik["birth_order"]):
						havchik_cells.erase(old_cell)
					havchik_cells[next_cell] = int(havchik["birth_order"])

					if stone_cells.has(next_cell):
						havchik["pending_eat"] = true
						havchik["movement_mode"] = "eat"
						havchik["has_target"] = true
						havchik["target_cell"] = next_cell
					elif _path_is_empty(havchik):
						havchik["has_target"] = false
						havchik["target_cell"] = Vector2i(-1, -1)
						havchik["movement_mode"] = "idle"

		if ate_this_tick:
			havchik["hunger_seconds"] = 0
		else:
			havchik["hunger_seconds"] = int(havchik["hunger_seconds"]) + 1

		if int(havchik["hunger_seconds"]) >= applied_havchik_life_seconds:
			havchik["alive"] = false
			havchik["dead_seconds"] = 0
			havchik["removed"] = false
			havchik["path"] = []
			havchik["pending_eat"] = false
			havchik["has_target"] = false
			havchik["target_cell"] = Vector2i(-1, -1)
			havchik["movement_mode"] = "idle"
			havchik["next_auto_search_time"] = simulation_time + AUTO_SEARCH_RETRY_SECONDS

			var dead_cell: Vector2i = havchik["cell"]
			if havchik_cells.has(dead_cell) and int(havchik_cells[dead_cell]) == int(havchik["birth_order"]):
				havchik_cells.erase(dead_cell)

			if int(havchik["birth_order"]) == selected_havchik_birth_order:
				selected_havchik_birth_order = -1

		havchiks[i] = havchik


func _update_dead_havchik_cleanup_only() -> void:
	for i in range(havchiks.size()):
		var havchik: Dictionary = havchiks[i]

		if bool(havchik["alive"]):
			continue
		if bool(havchik["removed"]):
			continue

		havchik["dead_seconds"] = int(havchik["dead_seconds"]) + 1

		if int(havchik["dead_seconds"]) >= HAVCHIK_DEAD_VISIBLE_TIME:
			havchik["removed"] = true

		havchiks[i] = havchik


func _is_havchik_yellow(havchik: Dictionary) -> bool:
	if not bool(havchik["alive"]):
		return false
	return int(havchik["hunger_seconds"]) < _get_havchik_red_threshold()


func _spawn_havchik_births() -> void:
	var planned_targets: Dictionary = {}
	var claimed_cells: Dictionary = {}

	for havchik in havchiks:
		if not bool(havchik["alive"]):
			continue
		if not _is_havchik_yellow(havchik):
			continue

		var age_seconds: int = int(havchik["age_seconds"])
		var spawn_intervals_done: int = int(havchik["spawn_intervals_done"])

		if age_seconds < HAVCHIK_BIRTH_DELAY * (spawn_intervals_done + 1):
			continue

		var birth_order: int = int(havchik["birth_order"])
		var cell: Vector2i = havchik["cell"]
		var empty_neighbors: Array[Vector2i] = _get_empty_neighbors_for_havchik_birth(cell)

		if empty_neighbors.is_empty():
			continue

		var random_index: int = rng.randi_range(0, empty_neighbors.size() - 1)
		var target_cell: Vector2i = empty_neighbors[random_index]

		if claimed_cells.has(target_cell):
			continue

		claimed_cells[target_cell] = true
		planned_targets[birth_order] = target_cell

	for havchik in havchiks:
		if not bool(havchik["alive"]):
			continue

		var parent_birth_order: int = int(havchik["birth_order"])

		if not planned_targets.has(parent_birth_order):
			continue

		var parent_index: int = int(havchik_index_by_birth[parent_birth_order])
		var parent: Dictionary = havchiks[parent_index]

		parent["children_count"] = int(parent["children_count"]) + 1
		parent["spawn_intervals_done"] = int(parent["spawn_intervals_done"]) + 1

		var child_id: String = _make_havchik_child_id(parent)
		var target_cell: Vector2i = planned_targets[parent_birth_order]

		havchiks[parent_index] = parent
		_create_havchik(target_cell, child_id)


func _make_havchik_child_id(parent: Dictionary) -> String:
	var parent_id: String = str(parent["id"])
	var child_number: int = int(parent["children_count"])

	if parent_id == "H1_0":
		return "H1_" + str(child_number)

	return parent_id + "_" + str(child_number)


func _get_empty_neighbors_for_havchik_birth(cell: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []

	for offset in NEIGHBOR_OFFSETS:
		var neighbor: Vector2i = cell + offset

		if not _is_inside_board(neighbor):
			continue
		if not ALLOW_HAVCHIK_BIRTH_ON_STONE and stone_cells.has(neighbor):
			continue
		if havchik_cells.has(neighbor):
			continue
		if obstacle_cells.has(neighbor):
			continue

		result.append(neighbor)

	return result


func _count_alive_havchiks() -> int:
	var count: int = 0
	for havchik in havchiks:
		if bool(havchik["alive"]):
			count += 1
	return count


func _can_attempt_auto_search(havchik: Dictionary, required_auto_delay: int) -> bool:
	if int(havchik["age_seconds"]) < required_auto_delay:
		return false

	var next_time: int = int(havchik.get("next_auto_search_time", 0))
	return simulation_time >= next_time


func _schedule_next_auto_search(havchik: Dictionary, found_path: bool) -> void:
	if found_path:
		havchik["next_auto_search_time"] = simulation_time + 1
	else:
		havchik["next_auto_search_time"] = simulation_time + AUTO_SEARCH_RETRY_SECONDS


func _count_alive_stones() -> int:
	return stone_cells.size()


func _recalculate_score(track_time: bool = false) -> void:
	var alive_stones: int = _count_alive_stones()
	var alive_havchiks: int = _count_alive_havchiks()

	current_score = alive_stones * alive_havchiks
	max_score = max(max_score, current_score)
	if alive_havchiks > max_havchiks_reached:
		max_havchiks_reached = alive_havchiks
		max_havchiks_hold_seconds = 0

	if track_time and alive_havchiks > 0 and alive_havchiks == max_havchiks_reached:
		max_havchiks_hold_seconds += 1

	max_havchik_time_value = max_havchiks_reached * max_havchiks_hold_seconds


func _get_level_finish_reason() -> String:
	if not _is_crowned_havchik_alive():
		return "crowned havchik died"
	if _count_alive_stones() == 0:
		return "no stones left"
	if _count_alive_havchiks() == 0:
		return "no havchiks left"
	if simulation_time >= LEVEL_1_MAX_DURATION_SECONDS:
		return "time limit reached (5:00)"
	return ""


func _finish_level(reason: String) -> void:
	game_active = false
	game_over = true
	game_over_reason = reason

	_add_record_entry()
	_save_records_history()

	_refresh_score_ui()
	_request_redraw()


func _format_time(seconds_total: int) -> String:
	var clamped: int = max(0, seconds_total)
	var minutes: int = int(clamped / 60)
	var seconds: int = int(clamped % 60)
	return "%02d:%02d" % [minutes, seconds]


func _refresh_score_ui() -> void:
	if level_label == null:
		return

	var alive_stones: int = _count_alive_stones()
	var alive_havchiks: int = _count_alive_havchiks()
	var time_left: int = max(0, LEVEL_1_MAX_DURATION_SECONDS - simulation_time)

	level_label.text = "Level: " + str(current_level)
	stones_label.text = "Stones: " + str(alive_stones)
	havchiks_label.text = "Havchiks: " + str(alive_havchiks)
	score_now_label.text = "Score now: " + str(current_score)
	score_max_label.text = "Score max: " + str(max_score)
	time_label.text = "Time left: " + _format_time(time_left)
	if records_title_label != null:
		records_title_label.text = "Records (last 3)"
		record_1_label.text = "1) " + _history_record_text(0)
		record_2_label.text = "2) " + _history_record_text(1)
		record_3_label.text = "3) " + _history_record_text(2)
		records_max_label.text = "Best Hav*T: " + str(_get_records_max_value())

	if setup_panel != null and setup_panel.visible:
		status_label.text = "Status: setup"
	elif game_over:
		status_label.text = "Status: finished (" + game_over_reason + ")"
	else:
		status_label.text = "Status: running"


func _history_record_text(index: int) -> String:
	if index < 0 or index >= records_history.size():
		return "-"

	var entry: Dictionary = records_history[index]
	var hav_text: String = str(int(entry.get("max_hav", 0)))
	var hold_text: String = str(int(entry.get("hold_seconds", 0)))
	var value_text: String = str(int(entry.get("hav_time_value", 0)))
	return "Hav " + hav_text + " | Hav*T " + value_text + " (" + hold_text + "s)"


func _add_record_entry() -> void:
	var entry: Dictionary = {
		"timestamp": Time.get_datetime_string_from_system(),
		"max_hav": max_havchiks_reached,
		"hold_seconds": max_havchiks_hold_seconds,
		"hav_time_value": max_havchik_time_value,
		"hav_life_seconds": applied_havchik_life_seconds,
		"stone_wave_delay": applied_stone_wave_delay,
		"game_duration_seconds": simulation_time
	}
	records_history.insert(0, entry)


func _is_crowned_havchik_alive() -> bool:
	if crowned_havchik_birth_order < 0:
		return false
	if not havchik_index_by_birth.has(crowned_havchik_birth_order):
		return false

	var index: int = int(havchik_index_by_birth[crowned_havchik_birth_order])
	if index < 0 or index >= havchiks.size():
		return false

	var havchik: Dictionary = havchiks[index]
	return bool(havchik.get("alive", false))


func _get_records_max_value() -> int:
	var best_value: int = 0
	for entry in records_history:
		best_value = max(best_value, int(entry.get("hav_time_value", 0)))
	return best_value


func _load_records_history() -> void:
	records_history.clear()

	var read_path: String = ""
	if FileAccess.file_exists(RECORDS_FILE_RES_PATH):
		read_path = RECORDS_FILE_RES_PATH
	elif FileAccess.file_exists(RECORDS_FILE_USER_PATH):
		read_path = RECORDS_FILE_USER_PATH

	if read_path.is_empty():
		return

	var file: FileAccess = FileAccess.open(read_path, FileAccess.READ)
	if file == null:
		return

	while not file.eof_reached():
		var raw_line: String = file.get_line().strip_edges()
		if raw_line.is_empty():
			continue

		var parts: PackedStringArray = raw_line.split("\t")
		if parts.size() < 4:
			continue

		var entry: Dictionary = {
			"timestamp": parts[0],
			"max_hav": int(parts[1]),
			"hold_seconds": int(parts[2]),
			"hav_time_value": int(parts[3]),
			"hav_life_seconds": int(parts[4]) if parts.size() >= 5 else 0,
			"stone_wave_delay": int(parts[5]) if parts.size() >= 6 else 0,
			"game_duration_seconds": int(parts[6]) if parts.size() >= 7 else 0
		}
		records_history.append(entry)


func _save_records_history() -> void:
	if not _write_records_to_path(RECORDS_FILE_RES_PATH):
		_write_records_to_path(RECORDS_FILE_USER_PATH)


func _write_records_to_path(path: String) -> bool:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false

	for entry in records_history:
		var line: String = "%s\t%d\t%d\t%d\t%d\t%d\t%d" % [
			str(entry.get("timestamp", "")),
			int(entry.get("max_hav", 0)),
			int(entry.get("hold_seconds", 0)),
			int(entry.get("hav_time_value", 0)),
			int(entry.get("hav_life_seconds", 0)),
			int(entry.get("stone_wave_delay", 0)),
			int(entry.get("game_duration_seconds", 0))
		]
		file.store_line(line)

	return true


func _path_is_empty(havchik: Dictionary) -> bool:
	var path: Array = havchik["path"]
	return path.is_empty()


func _cell_blocked_for_havchik(cell: Vector2i, current_birth_order: int) -> bool:
	if obstacle_cells.has(cell):
		return true

	if not havchik_cells.has(cell):
		return false

	return int(havchik_cells[cell]) != current_birth_order


func _find_shortest_path(start: Vector2i, goal: Vector2i, moving_havchik_birth_order: int, allow_stones: bool = true) -> Array[Vector2i]:
	var result: Array[Vector2i] = []

	if start == goal:
		return result
	if not _is_inside_board(goal):
		return result
	if obstacle_cells.has(goal):
		return result
	if havchik_cells.has(goal) and int(havchik_cells[goal]) != moving_havchik_birth_order:
		return result
	if not allow_stones and stone_cells.has(goal):
		return result

	var open_set: Array[Vector2i] = [start]
	var in_open: Dictionary = {start: true}
	var came_from: Dictionary = {}
	var g_score: Dictionary = {start: 0}
	var f_score: Dictionary = {start: _chebyshev_distance(start, goal)}

	while not open_set.is_empty():
		var current_index: int = 0
		var current: Vector2i = open_set[0]
		var current_f: int = int(f_score[current])

		for i in range(1, open_set.size()):
			var candidate: Vector2i = open_set[i]
			var candidate_f: int = int(f_score[candidate])
			if candidate_f < current_f:
				current_f = candidate_f
				current = candidate
				current_index = i

		open_set.remove_at(current_index)
		in_open.erase(current)

		if current == goal:
			break

		for offset in NEIGHBOR_OFFSETS:
			var neighbor: Vector2i = current + offset

			if not _can_traverse_cell(neighbor, goal, moving_havchik_birth_order, allow_stones):
				continue

			var tentative_g: int = int(g_score[current]) + _movement_cost(neighbor)

			if not g_score.has(neighbor) or tentative_g < int(g_score[neighbor]):
				came_from[neighbor] = current
				g_score[neighbor] = tentative_g
				f_score[neighbor] = tentative_g + _chebyshev_distance(neighbor, goal)

				if not in_open.has(neighbor):
					open_set.append(neighbor)
					in_open[neighbor] = true

	if not came_from.has(goal):
		return result

	var reverse_path: Array[Vector2i] = []
	var step: Vector2i = goal

	while step != start:
		reverse_path.append(step)
		step = came_from[step]

	reverse_path.reverse()
	return reverse_path


func _can_traverse_cell(cell: Vector2i, goal: Vector2i, moving_havchik_birth_order: int, allow_stones: bool) -> bool:
	if not _is_inside_board(cell):
		return false
	if obstacle_cells.has(cell):
		return false
	if havchik_cells.has(cell) and int(havchik_cells[cell]) != moving_havchik_birth_order and cell != goal:
		return false
	if not allow_stones and stone_cells.has(cell):
		return false
	return true


func _movement_cost(cell: Vector2i) -> int:
	if stone_cells.has(cell):
		return 2
	return 1


func _reset_pointer_state() -> void:
	pointer_active = false
	pointer_is_obstacle_drag = false
	pointer_havchik_birth_order = -1
	pointer_press_pos = Vector2.ZERO


func _is_pointer_tap(release_pos: Vector2) -> bool:
	return pointer_press_pos.distance_to(release_pos) <= POINTER_TAP_THRESHOLD_PIXELS


func _try_move_selected_havchik_to_mouse(mouse_pos: Vector2) -> bool:
	if selected_havchik_birth_order == -1:
		return false

	var target_cell: Vector2i = _mouse_to_cell(mouse_pos)

	if not _is_inside_board(target_cell):
		selected_havchik_birth_order = -1
		_request_redraw()
		return true
	if stone_cells.has(target_cell):
		return true
	if havchik_cells.has(target_cell):
		return true
	if obstacle_cells.has(target_cell):
		return true

	var hav_index: int = int(havchik_index_by_birth[selected_havchik_birth_order])
	var havchik: Dictionary = havchiks[hav_index]

	if not bool(havchik["alive"]):
		selected_havchik_birth_order = -1
		return true

	var path: Array[Vector2i] = _find_shortest_path(
		havchik["cell"],
		target_cell,
		int(havchik["birth_order"]),
		true
	)

	havchik["path"] = path
	havchik["has_target"] = not path.is_empty()
	havchik["target_cell"] = target_cell
	havchik["movement_mode"] = "manual" if not path.is_empty() else "idle"

	havchiks[hav_index] = havchik
	selected_havchik_birth_order = -1
	_request_redraw()
	return true


func _cancel_obstacle_drag() -> void:
	obstacle_drag_active = false
	obstacle_drag_start_cell = Vector2i(-1, -1)
	obstacle_drag_end_cell = Vector2i(-1, -1)
	obstacle_drag_mode = ""
	_request_redraw()


func _handle_pointer_press(pointer_pos: Vector2) -> void:
	pointer_active = true
	pointer_press_pos = pointer_pos
	pointer_havchik_birth_order = _get_havchik_birth_order_at_mouse(pointer_pos)

	if pointer_havchik_birth_order != -1:
		pointer_is_obstacle_drag = false
		return

	pointer_is_obstacle_drag = true
	_begin_obstacle_drag(pointer_pos)


func _handle_pointer_motion(pointer_pos: Vector2) -> void:
	if not pointer_active:
		return
	if pointer_is_obstacle_drag:
		_update_obstacle_drag(pointer_pos)


func _handle_pointer_release(pointer_pos: Vector2) -> void:
	if not pointer_active:
		return

	var is_tap: bool = _is_pointer_tap(pointer_pos)

	if pointer_havchik_birth_order != -1 and is_tap:
		if selected_havchik_birth_order == pointer_havchik_birth_order:
			selected_havchik_birth_order = -1
		else:
			selected_havchik_birth_order = pointer_havchik_birth_order
		_request_redraw()

	elif pointer_is_obstacle_drag:
		if is_tap and _try_move_selected_havchik_to_mouse(pointer_pos):
			_cancel_obstacle_drag()
		else:
			_finish_obstacle_drag(pointer_pos)

	_reset_pointer_state()


func _input(event: InputEvent) -> void:
	if not game_active or setup_panel.visible:
		return

	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event
		if mouse_event.button_index != MOUSE_BUTTON_LEFT:
			return
		if mouse_event.pressed:
			_handle_pointer_press(mouse_event.position)
		else:
			_handle_pointer_release(mouse_event.position)
		return

	if event is InputEventMouseMotion:
		var mouse_motion: InputEventMouseMotion = event
		_handle_pointer_motion(mouse_motion.position)
		return

	if event is InputEventScreenTouch:
		var touch_event: InputEventScreenTouch = event
		if touch_event.pressed:
			_handle_pointer_press(touch_event.position)
		else:
			_handle_pointer_release(touch_event.position)
		return

	if event is InputEventScreenDrag:
		var drag_event: InputEventScreenDrag = event
		_handle_pointer_motion(drag_event.position)


func _mouse_to_cell(mouse_pos: Vector2) -> Vector2i:
	var local_in_ground: Vector2 = ground_layer.to_local(mouse_pos)
	return ground_layer.local_to_map(local_in_ground)


func _get_havchik_birth_order_at_mouse(mouse_pos: Vector2) -> int:
	for havchik in havchiks:
		if not bool(havchik["alive"]):
			continue
		if bool(havchik["removed"]):
			continue

		var cell: Vector2i = havchik["cell"]
		var center: Vector2 = to_global(_cell_center_local(cell))

		if mouse_pos.distance_to(center) <= HAVCHIK_RADIUS:
			return int(havchik["birth_order"])

	return -1


func _find_first_free_cell() -> Vector2i:
	for y in range(BOARD_SIZE):
		for x in range(BOARD_SIZE):
			var cell: Vector2i = Vector2i(x, y)

			if stone_cells.has(cell):
				continue
			if havchik_cells.has(cell):
				continue
			if obstacle_cells.has(cell):
				continue

			return cell

	return Vector2i(0, 0)


func _is_inside_board(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < BOARD_SIZE and cell.y >= 0 and cell.y < BOARD_SIZE


func _cell_center_local(cell: Vector2i) -> Vector2:
	var layer_local: Vector2 = ground_layer.map_to_local(cell)
	var world_pos: Vector2 = ground_layer.to_global(layer_local)
	return to_local(world_pos)


func _get_havchik_red_threshold() -> int:
	return max(1, int(round(applied_havchik_life_seconds * 0.5)))


func _get_havchik_brown_threshold() -> int:
	return max(_get_havchik_red_threshold() + 1, int(round(applied_havchik_life_seconds * 0.75)))


func _get_havchik_color(hunger_seconds: int, alive: bool, is_crowned: bool = false) -> Color:
	if not alive:
		return Color.BLACK

	var base_color: Color = Color(1.0, 0.9, 0.1)
	if hunger_seconds >= _get_havchik_brown_threshold():
		base_color = Color(0.45, 0.28, 0.12)
	elif hunger_seconds >= _get_havchik_red_threshold():
		base_color = Color(0.9, 0.2, 0.15)

	if is_crowned:
		var crown_tint: Color = Color(1.0, 0.92, 0.35)
		return base_color.lerp(crown_tint, 0.2)

	return base_color


func _get_havchik_mouth_angle(havchik: Dictionary) -> float:
	if bool(havchik["removed"]):
		return 0.0
	if not bool(havchik["alive"]):
		return 5.0

	var path: Array = havchik["path"]
	var pending_eat: bool = bool(havchik["pending_eat"])

	if pending_eat or not path.is_empty():
		return 16.0

	return 6.0


func _dir_to_angle(dir: Vector2i) -> float:
	if dir == Vector2i.ZERO:
		return 0.0
	return Vector2(dir.x, dir.y).angle()
