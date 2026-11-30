class_name Tuning
extends RefCounted

const INPUT_DEADZONE := 0.15
const EDGE_THRESHOLD := 0.85
const JUMP_UP_THRESHOLD := -0.55
const JUMP_NEUTRAL_THRESHOLD := 0.25
const CROUCH_DOWN_THRESHOLD := 0.6
const CROUCH_RELEASE_THRESHOLD := 0.25

const WALK_SPEED := 95.0
const RUN_SPEED := 250.0
const SPRINT_SPEED := 430.0
const RAMP_TIME := 1.5
const RUN_RAMP := 0.4
const SPRINT_RAMP := 0.62
const RAMP_HYSTERESIS := 0.1
const GROUND_ACCEL := 1400.0
const AIR_ACCEL := 700.0
const IDLE_FRICTION := 900.0
const LAND_FRICTION := 1300.0
const SKID_FRICTION := 300.0
const SKID_MIN_SPEED := 115.0
const SKID_MAX_TIME := 1.4
const IDLE_SPEED := 14.0
const BACKFLIP_MIN_SPEED := 190.0
const BACKFLIP_DRAG := 90.0

const GRAVITY := 1800.0
const MAX_FALL_SPEED := 1100.0
const JUMP_VELOCITY := -720.0
const COYOTE_TIME := 0.1
const JUMP_BUFFER_TIME := 0.1
const FLOOR_SNAP_LENGTH := 10.0
const SAFE_MARGIN := 0.08
const RESPAWN_Y := 1100.0

const CHARGE_TIME := 0.9
const CHARGE_MOVE_SCALE := 0.35
const CHARGE_JUMP_MULT := 1.414

const BACKFLIP_TIME := 0.6
const BACKFLIP_HOP := -660.0
const HERO_POSE_TIME := 0.35
const LAND_TIME := 0.18

const BREATH_SPEED := 2.2
const RUN_ANIM_MIN := 4.0
const RUN_ANIM_MAX := 12.0
const GLANCE_MIN := 1.8
const GLANCE_MAX := 4.2
const GLANCE_ANGLE := 1.0
const LAND_SQUASH := 7.0
const DUST_INTERVAL := 0.045
const DUST_PER_BURST := 2
const DUST_LIFE := 0.5
const DUST_GRAVITY := 260.0

const HIP_HEIGHT := 29.0
const TORSO := 24.0
const HEAD_R := 8.0
const THIGH := 17.0
const SHIN := 17.0
const UPPER_ARM := 13.0
const FOREARM := 13.0
const BODY_CENTER := Vector2(0.0, -38.0)
const FOOT_Y := -5.0
const DRAW_MIN_Y := -66.0
const DRAW_MAX_Y := -5.0

const BODY_COLOR := Color(0.92, 0.95, 1.0)
const OUTLINE_COLOR := Color(0.07, 0.09, 0.15)
const CHARGE_COLOR := Color(0.35, 0.92, 0.62)
const DUST_COLOR := Color(0.72, 0.78, 0.88)
const SHADOW_COLOR := Color(0.0, 0.0, 0.0, 0.25)
