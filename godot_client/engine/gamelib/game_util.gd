## Port of GameLib/GameUtil.cpp + EterLib/lineintersect_utils.cpp + ActorInstanceBattle.cpp IS_HUGE_RACE:
## Exact swept-cylinder collision and line-segment distance math used by CActorInstance::__NormalAttackProcess.
class_name GameUtil
extends RefCounted

const _MY_EPSILON: float = 0.1


# GameLib/ActorInstanceBattle.cpp:542 IS_HUGE_RACE
static func IS_HUGE_RACE(vnum: int) -> bool:
	return vnum == 2493 or vnum == 3960 or vnum == 3961 or vnum == 3962


# EterLib/lineintersect_utils.cpp:27 FindNearestPointOnLineSegment
static func _find_nearest_point_on_segment(a1: Vector3, l: Vector3, b: Vector3) -> Vector3:
	var d: float = l.length_squared()
	if d < _MY_EPSILON * _MY_EPSILON:
		return a1
	var ab: Vector3 = b - a1
	var param: float = clampf(ab.dot(l) / d, 0.0, 1.0)
	return a1 + l * param


# EterLib/lineintersect_utils.cpp IntersectLineSegments (closest pair vA on A1..A2, vB on B1..B2)
static func IntersectLineSegments(a1: Vector3, a2: Vector3, b1: Vector3, b2: Vector3) -> Array[Vector3]:
	var u: Vector3 = a2 - a1
	var v: Vector3 = b2 - b1
	var w: Vector3 = a1 - b1
	var a: float = u.dot(u)
	var b: float = u.dot(v)
	var c: float = v.dot(v)
	var d: float = u.dot(w)
	var e: float = v.dot(w)
	var denom: float = a * c - b * b

	if a < _MY_EPSILON * _MY_EPSILON:
		return [a1, _find_nearest_point_on_segment(b1, v, a1)]
	if c < _MY_EPSILON * _MY_EPSILON:
		return [_find_nearest_point_on_segment(a1, u, b1), b1]

	var s_n: float
	var s_d: float = denom
	var t_n: float
	var t_d: float = denom

	if denom < 1e-6:
		s_n = 0.0
		s_d = 1.0
		t_n = e
		t_d = c
	else:
		s_n = b * e - c * d
		t_n = a * e - b * d
		if s_n < 0.0:
			s_n = 0.0
			t_n = e
			t_d = c
		elif s_n > s_d:
			s_n = s_d
			t_n = e + b
			t_d = c

	if t_n < 0.0:
		t_n = 0.0
		if -d < 0.0:
			s_n = 0.0
		elif -d > a:
			s_n = s_d
		else:
			s_n = -d
			s_d = a
	elif t_n > t_d:
		t_n = t_d
		if (-d + b) < 0.0:
			s_n = 0.0
		elif (-d + b) > a:
			s_n = s_d
		else:
			s_n = -d + b
			s_d = a

	var sc: float = 0.0 if absf(s_n) < 1e-6 else (s_n / s_d)
	var tc: float = 0.0 if absf(t_n) < 1e-6 else (t_n / t_d)
	return [a1 + u * sc, b1 + v * tc]


# GameLib/GameUtil.cpp:6 DetectCollisionDynamicZCylinderVSDynamicZCylinder
static func DetectCollisionDynamicZCylinderVSDynamicZCylinder(
		s1_last: Vector3, s1_pos: Vector3, s1_radius: float,
		s2_last: Vector3, s2_pos: Vector3, s2_radius: float) -> bool:
	var c1_last := Vector3(s1_last.x, s1_last.y, 0.0)
	var c1_pos := Vector3(s1_pos.x, s1_pos.y, 0.0)
	var c2_last := Vector3(s2_last.x, s2_last.y, 0.0)
	var c2_pos := Vector3(s2_pos.x, s2_pos.y, 0.0)

	var r: float = s1_radius + s2_radius
	var rsq: float = r * r

	# AABB check (GameUtil.cpp:20-35)
	var mi1_x: float = minf(c1_last.x, c1_pos.x) - s1_radius
	var mi2_x: float = maxf(c1_last.x, c1_pos.x) + s1_radius
	var mi1_y: float = minf(c1_last.y, c1_pos.y) - s1_radius
	var mi2_y: float = maxf(c1_last.y, c1_pos.y) + s1_radius
	var mi3_x: float = minf(c2_last.x, c2_pos.x) - s2_radius
	var mi4_x: float = maxf(c2_last.x, c2_pos.x) + s2_radius
	var mi3_y: float = minf(c2_last.y, c2_pos.y) - s2_radius
	var mi4_y: float = maxf(c2_last.y, c2_pos.y) + s2_radius
	if mi4_x < mi1_x or mi2_x < mi3_x:
		return false
	if mi4_y < mi1_y or mi2_y < mi3_y:
		return false

	var pair: Array[Vector3] = IntersectLineSegments(c1_last, c1_pos, c2_last, c2_pos)
	return (pair[0] - pair[1]).length_squared() <= rsq
