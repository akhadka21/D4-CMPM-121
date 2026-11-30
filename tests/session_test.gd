extends "res://tests/test_case.gd"


## A session heading right from the middle of a 10x10 board, with a fixed seed.
func _running(grid := Vector2i(10, 10)) -> Session:
	return Session.new(grid, 7)


func test_a_tick_moves_the_dragon_head() -> void:
	var session := _running()
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(6, 5))


func test_the_dragon_starts_on_open_floor_inside_a_wall() -> void:
	var session := Session.new(Vector2i(10, 10))
	assert_true(session.board.is_solid(Vector2i(0, 0)))
	assert_true(not session.board.is_solid(session.dragon.body[0]))


# --- Step 1: passengers and growth ---------------------------------------------------


func test_picking_up_a_passenger_adds_cars() -> void:
	var session := _running()
	var length := session.dragon.body.size()
	session.passenger = session.dragon.body[0] + Vector2i.RIGHT
	session.tick()  # picks up; the new cars join on the following ticks
	for i in Session.CARS_PER_PASSENGER:
		session.tick()
	assert_eq(session.dragon.body.size(), length + Session.CARS_PER_PASSENGER)
	session.tick()  # and then it stops growing
	assert_eq(session.dragon.body.size(), length + Session.CARS_PER_PASSENGER)


func test_the_score_counts_passengers() -> void:
	var session := _running()
	assert_eq(session.score, 0)
	session.passenger = session.dragon.body[0] + Vector2i.RIGHT
	session.tick()
	assert_eq(session.score, 1)
	session.passenger = session.dragon.body[0] + Vector2i.RIGHT
	session.tick()
	assert_eq(session.score, 2)


func test_a_new_passenger_waits_after_a_pickup() -> void:
	var session := _running()
	var cell := session.dragon.body[0] + Vector2i.RIGHT
	session.passenger = cell
	session.tick()
	assert_true(session.passenger != cell)
	assert_true(session.passenger != Session.NO_PASSENGER)


func test_passengers_never_appear_on_the_train_or_a_wall() -> void:
	# A crowded 6x6 board: 16 open cells, 4 of them train, so a bad pick would show fast.
	var session := Session.new(Vector2i(6, 6), 3)
	for i in 300:
		session.place_passenger()
		assert_true(session.passenger not in session.dragon.body)
		assert_true(not session.board.is_solid(session.passenger))


func test_the_same_seed_places_the_same_passengers() -> void:
	var a := Session.new(Vector2i(12, 12), 42)
	var b := Session.new(Vector2i(12, 12), 42)
	for i in 20:
		assert_eq(a.passenger, b.passenger)
		a.place_passenger()
		b.place_passenger()


func test_a_full_board_has_no_passenger() -> void:
	# 3x3 interior on a 5x5 board, filled completely by the train.
	var session := Session.new(Vector2i(5, 5))
	var cells: Array[Vector2i] = []
	for y in range(1, 4):
		for x in range(1, 4):
			cells.append(Vector2i(x, y))
	session.dragon.body = cells
	session.place_passenger()
	assert_eq(session.passenger, Session.NO_PASSENGER)


func test_the_session_reports_pickups() -> void:
	var session := _running()
	var heard := []
	session.boarded.connect(func(cell): heard.append(cell))
	session.passenger = Vector2i(6, 5)
	session.tick()
	assert_eq(heard, [Vector2i(6, 5)])
