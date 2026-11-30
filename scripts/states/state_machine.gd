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
const StunState = preload("res://scripts/states/stun.gd")
const FrontFlipState = preload("res://scripts/states/front_flip.gd")
const AirBackflipState = preload("res://scripts/states/air_backflip.gd")
const DiveState = preload("res://scripts/states/dive.gd")
const SpinDiveState = preload("res://scripts/states/spin_dive.gd")
const DiveLandState = preload("res://scripts/states/dive_land.gd")
const RollState = preload("res://scripts/states/roll.gd")
const StandUpState = preload("res://scripts/states/stand_up.gd")
const HangingState = preload("res://scripts/states/hanging.gd")
const PullUpState = preload("res://scripts/states/pull_up.gd")
const WallSlideState = preload("res://scripts/states/wall_slide.gd")
const WallRunState = preload("res://scripts/states/wall_run.gd")
const VaultState = preload("res://scripts/states/vault.gd")

var states: Dictionary = {}
var current: PlayerState
var current_name: StringName = &"idle"

func setup(player: Stickman) -> void:
	_add(&"idle", IdleState.new(), player)
	_add(&"run", RunState.new(), player)
	_add(&"sprint", SprintState.new(), player)
	_add(&"skid", SkidState.new(), player)
	_add(&"jump", JumpState.new(), player)
	_add(&"fall", FallState.new(), player)
	_add(&"land", LandState.new(), player)
	_add(&"crouch_charge", CrouchState.new(), player)
	_add(&"backflip_turn", BackflipState.new(), player)
	_add(&"stun", StunState.new(), player)
	_add(&"front_flip", FrontFlipState.new(), player)
	_add(&"air_backflip", AirBackflipState.new(), player)
	_add(&"dive", DiveState.new(), player)
	_add(&"spin_dive", SpinDiveState.new(), player)
	_add(&"dive_land", DiveLandState.new(), player)
	_add(&"roll", RollState.new(), player)
	_add(&"stand_up", StandUpState.new(), player)
	_add(&"hanging", HangingState.new(), player)
	_add(&"pull_up", PullUpState.new(), player)
	_add(&"wall_slide", WallSlideState.new(), player)
	_add(&"wall_run", WallRunState.new(), player)
	_add(&"vault", VaultState.new(), player)

func _add(state_name: StringName, state: PlayerState, player: Stickman) -> void:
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
