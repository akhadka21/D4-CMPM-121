## One run at the game: the board and the train on it, from the first tick until the
## run ends. Rules that involve more than the train (passengers, score, what the train
## can run into) belong here, so Dragon stays about movement and app/ only draws.
class_name Session
extends RefCounted

## A passenger was picked up at this cell (the score has already gone up).
signal boarded(cell: Vector2i)

const CARS_PER_PASSENGER := 1
const NO_PASSENGER := Vector2i(-1, -1)  # every free cell is full of train: nowhere to wait

var board: Board
var dragon: Dragon
var passenger := NO_PASSENGER  # the cell where the next passenger waits
var score := 0  # passengers picked up this run
var rng := RandomNumberGenerator.new()


## rng_seed fixes where passengers appear, so tests can predict it; the game passes a
## different one each run.
func _init(grid_size: Vector2i, rng_seed := 0) -> void:
	rng.seed = rng_seed
	board = Board.bordered(grid_size)
	dragon = Dragon.new(grid_size)
	place_passenger()


## One step of the rules: move, then pick up. TODO (step 2): collisions with the train's
## own cars and with solid tiles (board.is_solid).
func tick() -> void:
	dragon.tick()
	var head := dragon.body[0]
	if head == passenger:
		score += 1
		dragon.grow(CARS_PER_PASSENGER)
		place_passenger()
		boarded.emit(head)


## Put the next passenger on a random free cell: open floor with no train on it.
func place_passenger() -> void:
	var free: Array[Vector2i] = []
	for cell in board.tiles:
		if not board.is_solid(cell) and cell not in dragon.body:
			free.append(cell)
	passenger = NO_PASSENGER if free.is_empty() else free[rng.randi_range(0, free.size() - 1)]
