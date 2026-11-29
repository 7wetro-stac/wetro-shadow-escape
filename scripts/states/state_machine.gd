class_name StateMachine
extends Node

const IdleState = preload("res://scripts/states/idle.gd")
const RunState = preload("res://scripts/states/run.gd")
const SprintState = preload("res://scripts/states/sprint.gd")
const SkidState = preload("res://scripts/states/skid.gd")
const JumpState = preload("res://scripts/states/jump.gd")
const FallState = preload("res://scripts/states/fall.gd")
const LandState = preload("res://scripts/states/land.gd")
const CrouchState = preload("res://scripts/states/crouch_charge.gd")
const BackflipState = preload("res://scripts/states/backflip_turn.gd")

var states: Dictionary = {}
var current: PlayerState
var current_name: StringName = &"idle"


func setup(player) -> void:
	_add(&"idle", IdleState.new(), player)
	_add(&"run", RunState.new(), player)
	_add(&"sprint", SprintState.new(), player)
	_add(&"skid", SkidState.new(), player)
	_add(&"jump", JumpState.new(), player)
	_add(&"fall", FallState.new(), player)
	_add(&"land", LandState.new(), player)
	_add(&"crouch_charge", CrouchState.new(), player)
	_add(&"backflip_turn", BackflipState.new(), player)


func _add(state_name: StringName, state: PlayerState, player) -> void:
	state.setup(player, self)
	states[state_name] = state
	if current == null:
		current = state
		current_name = state_name
		current.enter(&"")


func change(next: StringName) -> void:
	if next == current_name or not states.has(next):
		return
	var previous := current_name
	current.exit()
	current = states[next]
	current_name = next
	current.enter(previous)


func physics_update(delta: float) -> void:
	current.physics_update(delta)


func can_jump() -> bool:
	return current.can_jump()
