# Dungeon Combat Core for Godot 4

![Training yard: a knight with a sword hits skeleton dummies, damage numbers pop up](screenshots/training_yard.gif)

**Want it running in a minute?** The free [Dungeon Starter Pack](https://pimlo.itch.io/dungeon-starter-pack) is this core plus a playable training yard, animated characters with real hands, a sword, props and sounds: open it in Godot 4 and press F5.

Four small, dependency-free GDScript building blocks for 3D melee combat:

| Script | What it does |
|---|---|
| `Health` (Node) | HP, defense (flat reduction, minimum 1 damage), short invulnerability after a hit, heal, revive. Signals `damaged`, `healed`, `died`, `changed`. |
| `Hitbox` (Area3D) | The damaging part of an attack. `activate(seconds)` opens a hit window; each target is hit once per swing; `team` prevents friendly fire. Signal `hit`. |
| `Hurtbox` (Area3D) | The vulnerable part of a character. Forwards hits to its `Health` (finds a sibling node named `Health` if none is set). |
| `DamageNumbers` | `DamageNumbers.spawn(node, amount)`: a floating number that pops up and fades. |

Hitboxes only scan one physics layer (`hurtbox_layer`, default 9), so they ignore walls, bodies and your other areas.

## Install
Copy `addons/dungeon_combat_kit` into your project (or install it from the Asset Library). There is nothing to enable:
the scripts register their class names.

## Example
Open this folder as a project and press F5: `example/example.tscn` is a tiny training yard with capsules.
WASD moves, Space attacks; the three dummies take damage, show numbers, fall over and get back up.
The whole example is one short script, `example/example.gd`.

## Minimal setup
On the attacker (for example a CharacterBody3D):
```gdscript
var hitbox: Hitbox

func _ready() -> void:
	hitbox = Hitbox.new()
	hitbox.team = &"player"
	hitbox.damage = 10
	hitbox.position = Vector3(0, 1, -0.9)  # in front of the attacker (-Z is forward)
	add_child(hitbox)

func attack() -> void:
	hitbox.activate(0.15)  # call this when the swing lands
```
On the target (a Node3D, so the damage numbers have a position):
```gdscript
func _ready() -> void:
	var health := Health.new()
	health.name = "Health"
	add_child(health)        # add Health before the Hurtbox: it looks for "Health" when it enters the tree
	add_child(Hurtbox.new()) # team defaults to &"enemy"
	health.damaged.connect(func(amount, _source): DamageNumbers.spawn(self, amount))
```

## Want more?
This is the free core of **Dungeon Combat Kit**, which adds a player controller, enemy AI, a character animator,
health bars, hit-stop, combat sounds and loot drops, plus a playable arena with animated characters:
https://pimlo.itch.io/dungeon-combat-kit-godot

A free starter pack with animated characters and a playable training yard built on this core:
https://pimlo.itch.io/dungeon-starter-pack

If you later add the full kit, it uses the same `addons/dungeon_combat_kit` folder and the same four scripts.

## Notes
- Built and tested with Godot 4.7.2 (Forward+). Other Godot 4 versions are untested.
- AI disclosure: this code was written with the help of Claude (Anthropic) and reviewed and tested by us.
- License: MIT, see LICENSE.md.
