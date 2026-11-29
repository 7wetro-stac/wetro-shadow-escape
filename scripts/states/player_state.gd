class_name PlayerState
extends RefCounted

var player: Stickman
var machine: StateMachine

func setup(owner: Stickman, state_machine: StateMachine) -> void:
	player = owner
	machine = state_machine

func enter(_previous: StringName) -> void:
	pass

func exit() -> void:
	pass

func physics_update(_delta: float) -> void:
	pass

func can_jump() -> bool:
	return false
