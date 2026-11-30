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
const FOOT_Y := -4.0
const DRAW_MIN_Y := -66.0
const DRAW_MAX_Y := -1.0

const BODY_COLOR := Color(0.92, 0.95, 1.0)
const OUTLINE_COLOR := Color(0.07, 0.09, 0.15)
const CHARGE_COLOR := Color(0.35, 0.92, 0.62)
const DUST_COLOR := Color(0.72, 0.78, 0.88)
const SHADOW_COLOR := Color(0.0, 0.0, 0.0, 0.25)

const SCALE := { "rig": 1.22, "target": 2.2, "capsule_radius": 19.5, "capsule_height": 91.2, "capsule_offset": Vector2(0.0, -45.6), "capsule_stand": 45.6 }
const CAMERA := { "zoom": 1.8, "smooth": 7.0, "lookahead": 90.0, "lookahead_ease": 5.0, "zoom_sprint": 1.08, "zoom_ease": 4.0, "shake_decay": 7.0, "shake_heavy": 9.0, "zoom_punch": 0.12, "zoom_punch_time": 0.18 }
const SLOWMO := { "scale": 0.4, "time": 0.25 }
const FLICK := { "min_speed": 950.0, "min_distance": 34.0, "cooldown": 0.22, "dive_min": 1250.0, "down": 0.5, "dir_min": 0.45 }
const ACROBAT := { "spin_time": 0.7, "flip_time": 0.55, "flip_tuck": 0.9, "max_rotations": 3, "air_margin": 0.12, "stun_time": 0.5, "dive_keep": 1.0 }
const LAND := { "roll_time": 0.25, "stand_time": 0.15, "recover_time": 0.4, "slide": 120.0, "squash": 5.0, "high_fall": 520.0, "upright_tol": 0.5, "back_tol": 0.55, "roll_prevent_stun": 480.0 }
const LEDGE := { "grab_range": 46.0, "reach": 30.0, "hand_height": 52.0, "hang_out": 6.0, "hang_drop": 50.0, "pull_time": 0.32, "stamina_drain": 6.0 }
const WALL := { "slide_speed": 130.0, "jump_x": 330.0, "jump_y": -640.0, "run_time": 0.45, "run_speed": 210.0, "run_min_speed": 200.0, "slide_min_time": 0.02 }
const VAULT := { "min_speed": 200.0, "max_height": 46.0, "reach": 26.0, "time": 0.3, "hop": -150.0 }
const STAMINA := { "max": 100.0, "sprint_drain": 16.0, "climb_drain": 12.0, "regen": 22.0, "sprint_min": 1.0 }
const SCORE := { "window": 2.0, "base": 100, "perfect": 50, "decay": 0.55, "cap": 5 }
const TAIL := { "points": 7, "segment": 5.0, "damping": 0.86, "gravity": 240.0, "speed_react": 0.55 }
const SHADOW := { "rx": 17.0, "ry": 5.5, "min_scale": 0.32, "max_dist": 320.0, "alpha": 0.22 }
const AFTERIMAGE := { "interval": 0.035, "life": 0.28, "alpha": 0.32 }
const DUST_ON_CONTACT := 3
const RIM_COLOR := Color(0.55, 0.95, 1.0, 0.5)
const HEADBAND_COLOR := Color(0.85, 0.25, 0.3, 1.0)
const SHOE_COLOR := Color(0.12, 0.14, 0.2, 1.0)
const STAMINA_COLOR := Color(0.45, 0.85, 1.0, 1.0)
const SCORE_COLOR := Color(1.0, 0.92, 0.55, 1.0)
