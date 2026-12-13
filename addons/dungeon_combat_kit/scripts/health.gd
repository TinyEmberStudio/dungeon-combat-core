class_name Health
extends Node
## Hit points for anything that can be hurt. Add it as a child of a player, enemy or breakable crate.

signal damaged(amount: int, source: Node)
signal healed(amount: int)
signal died(source: Node)
signal changed(hp: int, max_hp: int)

@export var max_hp := 100
@export var hp := 100
## Flat damage reduction (damage never goes below 1).
@export var defense := 0
## Seconds of invulnerability after a hit (0 = none).
@export var invulnerable_time := 0.25

var _invulnerable := 0.0


func _process(delta: float) -> void:
	_invulnerable = maxf(0.0, _invulnerable - delta)


func is_dead() -> bool:
	return hp <= 0


## Applies damage after defense. Returns the damage actually dealt (0 if ignored).
func take_damage(amount: int, source: Node = null) -> int:
	if is_dead() or _invulnerable > 0.0 or amount <= 0:
		return 0
	var dealt := maxi(1, amount - defense)
	hp = maxi(0, hp - dealt)
	_invulnerable = invulnerable_time
	damaged.emit(dealt, source)
	changed.emit(hp, max_hp)
	if hp == 0:
		died.emit(source)
	return dealt


func heal(amount: int) -> void:
	if is_dead() or amount <= 0:
		return
	var before := hp
	hp = mini(max_hp, hp + amount)
	if hp > before:
		healed.emit(hp - before)
		changed.emit(hp, max_hp)


func revive(full := true) -> void:
	hp = max_hp if full else maxi(1, hp)
	changed.emit(hp, max_hp)
