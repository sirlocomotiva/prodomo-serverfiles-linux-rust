class_name CollisionWorld
extends Node3D
## Port of GameLib/PhysicsObject + ActorInstanceCollisionDetection + AreaData .mdatr static collisions.
## Combines MapOutdoor terrain attributes (ATTRIBUTE_BLOCK), map bounds, and spatial-hashed
## building .mdatr colliders (planes, boxes, spheres, cylinders, AABBs, OBBs, and walkable height meshes).

const ATTRIBUTE_BLOCK: int = 1
const ATTRIBUTE_WATER: int = 2
const ATTRIBUTE_BANPK: int = 4
const ATTRIBUTE_OBJECT: int = 128

const COLLISION_TYPE_PLANE: int = 0
const COLLISION_TYPE_BOX: int = 1
const COLLISION_TYPE_SPHERE: int = 2
const COLLISION_TYPE_CYLINDER: int = 3
const COLLISION_TYPE_AABB: int = 4
const COLLISION_TYPE_OBB: int = 5

const GRID_CELL_SIZE: float = 16.0
const MAX_STEP_HEIGHT: float = 0.85
const DEFAULT_ACTOR_HEIGHT: float = 1.8
const TERRAIN_PROBE_SCALE: float = 0.72
const RING_8_DIRS: Array[Vector2] = [
	Vector2(1.0, 0.0),
	Vector2(0.70710678, 0.70710678),
	Vector2(0.0, 1.0),
	Vector2(-0.70710678, 0.70710678),
	Vector2(-1.0, 0.0),
	Vector2(-0.70710678, -0.70710678),
	Vector2(0.0, -1.0),
	Vector2(0.70710678, -0.70710678),
]

var map_outdoor: Node3D = null
var map_width_m: float = 1024.0
var map_depth_m: float = 1280.0

var _next_collider_id: int = 1
var _colliders: Dictionary = {}        # id: int -> Dictionary
var _grid: Dictionary = {}             # Vector2i -> Array[int] (collider ids)
var _chunk_colliders: Dictionary = {}  # Vector2i -> Array[int]
var _height_tris: Dictionary = {}      # Vector2i (grid cell) -> Array[Dictionary] {a, b, c, min_y, max_y, chunk_key}
var _synced_chunks: Dictionary = {}    # Vector2i -> bool


## Faithfully ports GameLib/PhysicsObject (CPhysicsObject) ease-out knockback sliding.
class KnockbackPhysics extends RefCounted:
	var velocity: Vector3 = Vector3.ZERO
	var acceleration: Vector3 = Vector3.ZERO
	var friction: float = 10.5
	var min_speed: float = 0.08
	var active: bool = false

	func set_knockback(direction: Vector3, impulse: float, damping: float = 10.5) -> void:
		var flat := Vector3(direction.x, 0.0, direction.z)
		if flat.length_squared() < 1e-6:
			flat = Vector3.BACK
		else:
			flat = flat.normalized()
		velocity = flat * maxf(0.0, impulse)
		friction = maxf(1.0, damping)
		active = velocity.length_squared() > (min_speed * min_speed)

	func add_force(force: Vector3) -> void:
		velocity += Vector3(force.x, 0.0, force.z)
		active = velocity.length_squared() > (min_speed * min_speed)

	func is_moving() -> bool:
		return active and velocity.length_squared() > (min_speed * min_speed)

	func clear() -> void:
		velocity = Vector3.ZERO
		acceleration = Vector3.ZERO
		active = false

	func update(delta: float, current_pos: Vector3, collision_world: CollisionWorld = null, radius: float = 0.45) -> Vector3:
		if not active or delta <= 0.0:
			return current_pos
		velocity += acceleration * delta
		# Exponential ease-out damping (framerate-independent CPhysicsObject friction)
		var damp: float = exp(-friction * delta)
		var avg_vel: Vector3 = velocity * (0.5 * (1.0 + damp))
		velocity *= damp
		velocity.y = 0.0

		var disp: Vector3 = avg_vel * delta
		var desired: Vector3 = current_pos + disp
		var resolved: Vector3 = desired
		if collision_world != null:
			resolved = collision_world.resolve_movement(current_pos, desired, radius)
			# If completely blocked against a wall, bleed velocity quickly
			var actual_dx: float = resolved.x - current_pos.x
			var actual_dz: float = resolved.z - current_pos.z
			var want_len2: float = disp.x * disp.x + disp.z * disp.z
			var got_len2: float = actual_dx * actual_dx + actual_dz * actual_dz
			if want_len2 > 1e-6 and got_len2 < want_len2 * 0.15:
				velocity *= 0.25

		if velocity.length_squared() <= (min_speed * min_speed):
			velocity = Vector3.ZERO
			active = false
		return resolved


func set_map_outdoor(outdoor: Node3D, width_m: float = -1.0, depth_m: float = -1.0) -> void:
	map_outdoor = outdoor
	_synced_chunks.clear()
	clear_static_colliders()
	if width_m > 0.0 and depth_m > 0.0:
		map_width_m = width_m
		map_depth_m = depth_m
	elif outdoor != null:
		_refresh_bounds_from_outdoor()


func set_map_bounds(width_m: float, depth_m: float) -> void:
	map_width_m = maxf(64.0, width_m)
	map_depth_m = maxf(64.0, depth_m)


func _refresh_bounds_from_outdoor() -> void:
	if map_outdoor == null:
		return
	var w_val: Variant = map_outdoor.get(&"map_width_m")
	var d_val: Variant = map_outdoor.get(&"map_depth_m")
	if w_val != null and float(w_val) > 0.0:
		map_width_m = float(w_val)
	else:
		var sx: Variant = map_outdoor.get(&"size_x")
		if sx != null and int(sx) > 0:
			map_width_m = float(int(sx)) * 256.0
	if d_val != null and float(d_val) > 0.0:
		map_depth_m = float(d_val)
	else:
		var sy: Variant = map_outdoor.get(&"size_y")
		if sy != null and int(sy) > 0:
			map_depth_m = float(int(sy)) * 256.0


func clear_static_colliders() -> void:
	_colliders.clear()
	_grid.clear()
	_chunk_colliders.clear()
	_height_tris.clear()
	_synced_chunks.clear()


func clear_chunk_colliders(chunk_key: Vector2i) -> void:
	if _chunk_colliders.has(chunk_key):
		var ids: Array = _chunk_colliders[chunk_key]
		for cid_v in ids:
			var cid: int = int(cid_v)
			if _colliders.has(cid):
				var entry: Dictionary = _colliders[cid]
				var cells: Array = entry.get("cells", [])
				for cell_v in cells:
					var cell: Vector2i = cell_v
					if _grid.has(cell):
						var arr: Array = _grid[cell]
						arr.erase(cid)
						if arr.is_empty():
							_grid.erase(cell)
				_colliders.erase(cid)
		_chunk_colliders.erase(chunk_key)

	# Remove height triangles belonging to this chunk
	var empty_hcells: Array[Vector2i] = []
	for hcell_v in _height_tris.keys():
		var hcell: Vector2i = hcell_v
		var tris: Array = _height_tris[hcell]
		for i in range(tris.size() - 1, -1, -1):
			var tri: Dictionary = tris[i]
			if tri.get("chunk_key", Vector2i(-999, -999)) == chunk_key:
				tris.remove_at(i)
		if tris.is_empty():
			empty_hcells.append(hcell)
	for hcell in empty_hcells:
		_height_tris.erase(hcell)
	_synced_chunks.erase(chunk_key)


func add_mdatr_colliders(mdatr_data: Dictionary, world_transform: Transform3D, chunk_key: Vector2i = Vector2i(-1, -1)) -> void:
	if mdatr_data.is_empty() or not bool(mdatr_data.get("ok", true)):
		return
	var scale_vec: Vector3 = world_transform.basis.get_scale()
	var max_scale: float = maxf(absf(scale_vec.x), maxf(absf(scale_vec.y), absf(scale_vec.z)))
	if max_scale < 0.001:
		max_scale = 1.0
	var world_rot: Quaternion = world_transform.basis.orthonormalized().get_rotation_quaternion()

	var cols: Array = mdatr_data.get("collisions", [])
	for col_v in cols:
		if not (col_v is Dictionary):
			continue
		var col: Dictionary = col_v
		var ctype: int = int(col.get("type", COLLISION_TYPE_SPHERE))
		var local_pos: Vector3 = col.get("position", Vector3.ZERO)
		var local_dims: Vector3 = col.get("dimensions", Vector3.ONE)
		var local_rot: Quaternion = col.get("rotation", Quaternion.IDENTITY)
		var local_radius: float = float(col.get("radius", 0.0))

		var wpos: Vector3 = world_transform * local_pos
		var wrot: Quaternion = (world_rot * local_rot).normalized()
		var wdims: Vector3 = Vector3(
			absf(local_dims.x * scale_vec.x),
			absf(local_dims.y * scale_vec.y),
			absf(local_dims.z * scale_vec.z)
		)
		var wradius: float = absf(local_radius) * max_scale
		_insert_collider(ctype, wpos, wdims, wrot, wradius, chunk_key)

	var hverts: PackedVector3Array = mdatr_data.get("height_verts", PackedVector3Array())
	var tri_count: int = hverts.size() / 3
	for t in range(tri_count):
		var a: Vector3 = world_transform * hverts[t * 3]
		var b: Vector3 = world_transform * hverts[t * 3 + 1]
		var c: Vector3 = world_transform * hverts[t * 3 + 2]
		_insert_height_triangle(a, b, c, chunk_key)


func add_raw_collider(col: Dictionary, chunk_key: Vector2i = Vector2i(-1, -1)) -> void:
	if col.is_empty():
		return
	var ctype: int = int(col.get("type", COLLISION_TYPE_SPHERE))
	var wpos: Vector3 = col.get("position", col.get("pos", Vector3.ZERO))
	var wdims: Vector3 = col.get("dimensions", col.get("dims", Vector3.ONE))
	var wrot: Quaternion = col.get("rotation", col.get("rot", Quaternion.IDENTITY))
	var wradius: float = float(col.get("radius", 0.5))
	if wrot.length_squared() < 1e-6:
		wrot = Quaternion.IDENTITY
	else:
		wrot = wrot.normalized()
	_insert_collider(ctype, wpos, wdims, wrot, wradius, chunk_key)


## Pulls newly streamed TerrainChunk collisions from MapOutdoor automatically.
func sync_from_map_outdoor() -> void:
	if map_outdoor == null:
		return
	_refresh_bounds_from_outdoor()
	var loaded_chunks_v: Variant = map_outdoor.get(&"loaded_chunks")
	if loaded_chunks_v == null:
		loaded_chunks_v = map_outdoor.get(&"chunks")
	if not (loaded_chunks_v is Dictionary):
		return
	var loaded_chunks: Dictionary = loaded_chunks_v

	# Remove chunks that were unloaded
	var to_remove: Array[Vector2i] = []
	for key_v in _synced_chunks.keys():
		var key: Vector2i = key_v
		if not loaded_chunks.has(key):
			to_remove.append(key)
	for key in to_remove:
		clear_chunk_colliders(key)

	# Add newly loaded chunks
	for key_v in loaded_chunks.keys():
		if not (key_v is Vector2i):
			continue
		var key: Vector2i = key_v
		if _synced_chunks.has(key):
			continue
		var chunk_node: Variant = loaded_chunks[key]
		if chunk_node is Object and chunk_node.has_method(&"get_collisions"):
			var col_list: Array = chunk_node.call(&"get_collisions")
			for item_v in col_list:
				if item_v is Dictionary:
					var item: Dictionary = item_v
					if item.has("mdatr") and item.has("transform"):
						add_mdatr_colliders(item["mdatr"], item["transform"], key)
					else:
						add_raw_collider(item, key)
		_synced_chunks[key] = true


func _insert_collider(ctype: int, wpos: Vector3, wdims: Vector3, wrot: Quaternion, wradius: float, chunk_key: Vector2i) -> void:
	# Convert Box (type 1) full dims to half-extents; AABB/OBB (4,5) are already half-extents.
	var half_ext: Vector3 = wdims
	if ctype == COLLISION_TYPE_BOX:
		half_ext = wdims * 0.5
	elif ctype == COLLISION_TYPE_PLANE:
		half_ext = Vector3(maxf(0.1, wdims.x * 0.5), 0.25, maxf(0.1, wdims.z * 0.5))

	var bound_r: float = wradius
	if ctype == COLLISION_TYPE_BOX or ctype == COLLISION_TYPE_AABB or ctype == COLLISION_TYPE_OBB or ctype == COLLISION_TYPE_PLANE:
		bound_r = Vector2(half_ext.x, half_ext.z).length()
	if bound_r < 0.05 or bound_r > 120.0:
		return

	var cid: int = _next_collider_id
	_next_collider_id += 1
	var min_cx: int = int(floor((wpos.x - bound_r) / GRID_CELL_SIZE))
	var max_cx: int = int(floor((wpos.x + bound_r) / GRID_CELL_SIZE))
	var min_cz: int = int(floor((wpos.z - bound_r) / GRID_CELL_SIZE))
	var max_cz: int = int(floor((wpos.z + bound_r) / GRID_CELL_SIZE))

	var cells: Array[Vector2i] = []
	for gx in range(min_cx, max_cx + 1):
		for gz in range(min_cz, max_cz + 1):
			var ckey := Vector2i(gx, gz)
			cells.append(ckey)
			if not _grid.has(ckey):
				_grid[ckey] = []
			(_grid[ckey] as Array).append(cid)

	_colliders[cid] = {
		"id": cid,
		"type": ctype,
		"pos": wpos,
		"half_ext": half_ext,
		"rot": wrot,
		"inv_rot": wrot.inverse(),
		"radius": wradius,
		"height": maxf(wdims.y, 1.0),
		"bound_r": bound_r,
		"cells": cells,
	}
	if not _chunk_colliders.has(chunk_key):
		_chunk_colliders[chunk_key] = []
	(_chunk_colliders[chunk_key] as Array).append(cid)


func _insert_height_triangle(a: Vector3, b: Vector3, c: Vector3, chunk_key: Vector2i) -> void:
	var min_x: float = minf(a.x, minf(b.x, c.x))
	var max_x: float = maxf(a.x, maxf(b.x, c.x))
	var min_z: float = minf(a.z, minf(b.z, c.z))
	var max_z: float = maxf(a.z, maxf(b.z, c.z))
	var min_y: float = minf(a.y, minf(b.y, c.y))
	var max_y: float = maxf(a.y, maxf(b.y, c.y))

	var min_gx: int = int(floor(min_x / GRID_CELL_SIZE))
	var max_gx: int = int(floor(max_x / GRID_CELL_SIZE))
	var min_gz: int = int(floor(min_z / GRID_CELL_SIZE))
	var max_gz: int = int(floor(max_z / GRID_CELL_SIZE))

	var tri := {
		"a": a, "b": b, "c": c,
		"min_x": min_x, "max_x": max_x,
		"min_z": min_z, "max_z": max_z,
		"min_y": min_y, "max_y": max_y,
		"chunk_key": chunk_key,
	}
	for gx in range(min_gx, max_gx + 1):
		for gz in range(min_gz, max_gz + 1):
			var cell := Vector2i(gx, gz)
			if not _height_tris.has(cell):
				_height_tris[cell] = []
			(_height_tris[cell] as Array).append(tri)


func get_ground_height(wx: float, wz: float, ref_y: float = -1e6) -> float:
	var terrain_h: float = 0.0
	if map_outdoor != null and map_outdoor.has_method(&"get_height"):
		terrain_h = float(map_outdoor.call(&"get_height", wx, wz))
	var h: float = terrain_h

	var cell := Vector2i(int(floor(wx / GRID_CELL_SIZE)), int(floor(wz / GRID_CELL_SIZE)))
	if _height_tris.has(cell):
		var tris: Array = _height_tris[cell]
		var step_cap: float = maxf(ref_y, terrain_h) + MAX_STEP_HEIGHT if ref_y > -1e5 else 1e9
		for tri_v in tris:
			var tri: Dictionary = tri_v
			if wx < float(tri["min_x"]) or wx > float(tri["max_x"]) or wz < float(tri["min_z"]) or wz > float(tri["max_z"]):
				continue
			if float(tri["min_y"]) > step_cap:
				continue
			var hit_y: float = _sample_triangle_y(wx, wz, tri["a"], tri["b"], tri["c"])
			if hit_y > -1e5 and hit_y <= step_cap and hit_y > h:
				h = hit_y
	return h


static func _sample_triangle_y(px: float, pz: float, a: Vector3, b: Vector3, c: Vector3) -> float:
	var v0x: float = c.x - a.x
	var v0z: float = c.z - a.z
	var v1x: float = b.x - a.x
	var v1z: float = b.z - a.z
	var v2x: float = px - a.x
	var v2z: float = pz - a.z

	var dot00: float = v0x * v0x + v0z * v0z
	var dot01: float = v0x * v1x + v0z * v1z
	var dot02: float = v0x * v2x + v0z * v2z
	var dot11: float = v1x * v1x + v1z * v1z
	var dot12: float = v1x * v2x + v1z * v2z
	var denom: float = dot00 * dot11 - dot01 * dot01
	if absf(denom) < 1e-7:
		return -1e6
	var inv_d: float = 1.0 / denom
	var u: float = (dot11 * dot02 - dot01 * dot12) * inv_d
	var v: float = (dot00 * dot12 - dot01 * dot02) * inv_d
	if u >= -0.001 and v >= -0.001 and (u + v) <= 1.001:
		return a.y + u * (c.y - a.y) + v * (b.y - a.y)
	return -1e6


func _terrain_block_info(wx: float, wz: float, radius: float) -> Dictionary:
	var center_blocked: bool = false
	var blocked_count: int = 0
	var push := Vector2.ZERO
	if map_outdoor == null or not map_outdoor.has_method(&"is_blocked"):
		return {
			"center_blocked": false,
			"blocked_count": 0,
			"push": Vector2.ZERO,
		}

	if bool(map_outdoor.call(&"is_blocked", wx, wz)):
		center_blocked = true
		blocked_count += 1

	if radius > 0.15:
		var r_probe: float = radius * TERRAIN_PROBE_SCALE
		var away := Vector2.ZERO
		var ring_blocked: int = 0
		for dir in RING_8_DIRS:
			if bool(map_outdoor.call(&"is_blocked", wx + dir.x * r_probe, wz + dir.y * r_probe)):
				away -= dir
				ring_blocked += 1
		blocked_count += ring_blocked
		if ring_blocked > 0 and away.length_squared() > 1e-5:
			var depth: float = r_probe * clampf(float(ring_blocked) / 4.0, 0.28, 1.05)
			if center_blocked:
				depth += r_probe * 0.35
			push = away.normalized() * depth

	return {
		"center_blocked": center_blocked,
		"blocked_count": blocked_count,
		"push": push,
	}


func _is_terrain_blocked_at(pos: Vector3, radius: float) -> bool:
	var info: Dictionary = _terrain_block_info(pos.x, pos.z, radius)
	return int(info["blocked_count"]) > 0


func is_position_blocked(pos: Vector3, radius: float = 0.45) -> bool:
	var margin: float = maxf(radius, 0.5)
	if pos.x < margin or pos.z < margin or pos.x > map_width_m - margin or pos.z > map_depth_m - margin:
		return true

	# 1. Check MapOutdoor terrain ATTRIBUTE_BLOCK (center + 8-point ring)
	if _is_terrain_blocked_at(pos, radius):
		return true

	# 2. Check spatial-hashed .mdatr static building colliders
	return _has_static_collider_overlap(pos, radius)


func _has_static_collider_overlap(pos: Vector3, radius: float) -> bool:
	var min_gx: int = int(floor((pos.x - radius) / GRID_CELL_SIZE))
	var max_gx: int = int(floor((pos.x + radius) / GRID_CELL_SIZE))
	var min_gz: int = int(floor((pos.z - radius) / GRID_CELL_SIZE))
	var max_gz: int = int(floor((pos.z + radius) / GRID_CELL_SIZE))
	var tested: Dictionary = {}

	for gx in range(min_gx, max_gx + 1):
		for gz in range(min_gz, max_gz + 1):
			var ckey := Vector2i(gx, gz)
			if not _grid.has(ckey):
				continue
			var ids: Array = _grid[ckey]
			for cid_v in ids:
				var cid: int = int(cid_v)
				if tested.has(cid):
					continue
				tested[cid] = true
				var col: Dictionary = _colliders.get(cid, {})
				if not col.is_empty() and _test_collider_overlap(pos, radius, col):
					return true
	return false


func _test_collider_overlap(pos: Vector3, radius: float, col: Dictionary) -> bool:
	return _collider_push_out(pos, radius, col).length_squared() > 1e-8


func _collider_push_out(pos: Vector3, radius: float, col: Dictionary) -> Vector2:
	var cpos: Vector3 = col["pos"]
	var bound_r: float = float(col["bound_r"])
	var dx: float = pos.x - cpos.x
	var dz: float = pos.z - cpos.z
	var quick_r: float = bound_r + radius
	if dx * dx + dz * dz >= quick_r * quick_r:
		return Vector2.ZERO

	var ctype: int = int(col["type"])
	var actor_min_y: float = pos.y + 0.15
	var actor_max_y: float = pos.y + DEFAULT_ACTOR_HEIGHT

	match ctype:
		COLLISION_TYPE_SPHERE:
			var r_sum: float = float(col["radius"]) + radius
			var dy: float = (pos.y + 0.9) - cpos.y
			var dist3_sq: float = dx * dx + dy * dy + dz * dz
			if dist3_sq >= r_sum * r_sum:
				return Vector2.ZERO
			var horiz_r: float = sqrt(maxf(0.0, r_sum * r_sum - dy * dy))
			var horiz_d: float = sqrt(dx * dx + dz * dz)
			if horiz_d >= horiz_r:
				return Vector2.ZERO
			var pen: float = (horiz_r - horiz_d) + 0.002
			if horiz_d > 1e-5:
				return Vector2(dx / horiz_d, dz / horiz_d) * pen
			return Vector2(pen, 0.0)
		COLLISION_TYPE_CYLINDER:
			var r_sum: float = float(col["radius"]) + radius
			var h: float = float(col["height"])
			if actor_max_y < cpos.y or actor_min_y > cpos.y + h:
				return Vector2.ZERO
			var d_sq: float = dx * dx + dz * dz
			if d_sq >= r_sum * r_sum:
				return Vector2.ZERO
			var d: float = sqrt(d_sq)
			var pen: float = (r_sum - d) + 0.002
			if d > 1e-5:
				return Vector2(dx / d, dz / d) * pen
			return Vector2(pen, 0.0)
		COLLISION_TYPE_BOX, COLLISION_TYPE_AABB, COLLISION_TYPE_OBB, COLLISION_TYPE_PLANE:
			var half_ext: Vector3 = col["half_ext"]
			var rot: Quaternion = col["rot"]
			var inv_rot: Quaternion = col["inv_rot"]
			var actor_center: Vector3 = pos + Vector3(0.0, 0.9, 0.0)
			var local_pt: Vector3 = inv_rot * (actor_center - cpos)
			if absf(local_pt.y) > half_ext.y + 0.85:
				return Vector2.ZERO
			var clamped_x: float = clampf(local_pt.x, -half_ext.x, half_ext.x)
			var clamped_z: float = clampf(local_pt.z, -half_ext.z, half_ext.z)
			var d_lx: float = local_pt.x - clamped_x
			var d_lz: float = local_pt.z - clamped_z
			var d_sq: float = d_lx * d_lx + d_lz * d_lz
			if d_sq > 1e-8:
				if d_sq >= radius * radius:
					return Vector2.ZERO
				var d: float = sqrt(d_sq)
				var pen: float = (radius - d) + 0.002
				var local_push := Vector3((d_lx / d) * pen, 0.0, (d_lz / d) * pen)
				var world_push: Vector3 = rot * local_push
				return Vector2(world_push.x, world_push.z)
			else:
				var dist_x: float = half_ext.x - absf(local_pt.x)
				var dist_z: float = half_ext.z - absf(local_pt.z)
				var local_push := Vector3.ZERO
				if dist_x <= dist_z:
					var sx: float = 1.0 if local_pt.x >= 0.0 else -1.0
					local_push.x = sx * (dist_x + radius + 0.002)
				else:
					var sz: float = 1.0 if local_pt.z >= 0.0 else -1.0
					local_push.z = sz * (dist_z + radius + 0.002)
				var world_push: Vector3 = rot * local_push
				return Vector2(world_push.x, world_push.z)
	return Vector2.ZERO


func _compute_push_out(pos: Vector3, radius: float, dynamic_obstacles: Array) -> Vector2:
	var work := pos

	# 1. Static .mdatr colliders (sequential Gauss-Seidel avoids double-push on coplanar seams)
	var query_r: float = radius + 0.35
	var min_gx: int = int(floor((work.x - query_r) / GRID_CELL_SIZE))
	var max_gx: int = int(floor((work.x + query_r) / GRID_CELL_SIZE))
	var min_gz: int = int(floor((work.z - query_r) / GRID_CELL_SIZE))
	var max_gz: int = int(floor((work.z + query_r) / GRID_CELL_SIZE))
	var tested: Dictionary = {}

	for gx in range(min_gx, max_gx + 1):
		for gz in range(min_gz, max_gz + 1):
			var ckey := Vector2i(gx, gz)
			if not _grid.has(ckey):
				continue
			var ids: Array = _grid[ckey]
			for cid_v in ids:
				var cid: int = int(cid_v)
				if tested.has(cid):
					continue
				tested[cid] = true
				var col: Dictionary = _colliders.get(cid, {})
				if col.is_empty():
					continue
				var cpush: Vector2 = _collider_push_out(work, radius, col)
				if cpush.length_squared() > 1e-8:
					work.x += cpush.x
					work.z += cpush.y

	# 2. Dynamic obstacles (Metin Stones hard=true -> 100%, Mobs/NPCs hard=false -> 65% soft slide)
	for obs_v in dynamic_obstacles:
		if not (obs_v is Dictionary):
			continue
		var obs: Dictionary = obs_v
		var opos: Vector3 = obs.get("pos", Vector3.ZERO)
		if absf(opos.y - work.y) > 2.6:
			continue
		var orad: float = float(obs.get("radius", 0.5))
		var is_hard: bool = bool(obs.get("hard", false))
		var dx: float = work.x - opos.x
		var dz: float = work.z - opos.z
		var r_sum: float = radius + orad
		var d_sq: float = dx * dx + dz * dz
		if d_sq >= r_sum * r_sum:
			continue
		var d: float = sqrt(d_sq)
		var pen: float = (r_sum - d) * (1.0 if is_hard else 0.65)
		if d > 1e-5:
			work.x += (dx / d) * pen
			work.z += (dz / d) * pen
		else:
			work.x += pen

	# 3. Terrain ATTRIBUTE_BLOCK 8-point ring outward normal
	var tinfo: Dictionary = _terrain_block_info(work.x, work.z, radius)
	var tpush: Vector2 = tinfo["push"]
	if tpush.length_squared() > 1e-8:
		work.x += tpush.x
		work.z += tpush.y

	return Vector2(work.x - pos.x, work.z - pos.z)


func _compute_static_block_severity(pos: Vector3, radius: float) -> Dictionary:
	var margin: float = maxf(radius, 0.5)
	var out_of_bounds: bool = (
		pos.x < margin or pos.z < margin or
		pos.x > map_width_m - margin or pos.z > map_depth_m - margin
	)
	var tinfo: Dictionary = _terrain_block_info(pos.x, pos.z, radius)
	var terrain_blocked_count: int = int(tinfo["blocked_count"])
	var static_pen: float = 0.0

	var min_gx: int = int(floor((pos.x - radius) / GRID_CELL_SIZE))
	var max_gx: int = int(floor((pos.x + radius) / GRID_CELL_SIZE))
	var min_gz: int = int(floor((pos.z - radius) / GRID_CELL_SIZE))
	var max_gz: int = int(floor((pos.z + radius) / GRID_CELL_SIZE))
	var tested: Dictionary = {}
	for gx in range(min_gx, max_gx + 1):
		for gz in range(min_gz, max_gz + 1):
			var ckey := Vector2i(gx, gz)
			if not _grid.has(ckey):
				continue
			var ids: Array = _grid[ckey]
			for cid_v in ids:
				var cid: int = int(cid_v)
				if tested.has(cid):
					continue
				tested[cid] = true
				var col: Dictionary = _colliders.get(cid, {})
				if not col.is_empty():
					static_pen += _collider_push_out(pos, radius, col).length()

	return {
		"out_of_bounds": out_of_bounds,
		"terrain_blocked_count": terrain_blocked_count,
		"terrain_center_blocked": bool(tinfo["center_blocked"]),
		"static_pen": static_pen,
		"is_blocked": out_of_bounds or terrain_blocked_count > 0 or static_pen > 1e-5,
	}


static func _is_severity_strictly_better(cand: Dictionary, base: Dictionary) -> bool:
	if not bool(cand["is_blocked"]) and bool(base["is_blocked"]):
		return true
	if bool(cand["out_of_bounds"]) and not bool(base["out_of_bounds"]):
		return false
	var c_cnt: int = int(cand["terrain_blocked_count"])
	var b_cnt: int = int(base["terrain_blocked_count"])
	if c_cnt < b_cnt:
		return true
	if c_cnt > b_cnt:
		return false
	return float(cand["static_pen"]) < float(base["static_pen"]) - 1e-4


func resolve_movement(from_pos: Vector3, desired_pos: Vector3, radius: float = 0.45, dynamic_obstacles: Array = []) -> Vector3:
	sync_from_map_outdoor()
	var margin: float = maxf(radius, 0.5)
	var clamped_x: float = clampf(desired_pos.x, margin, map_width_m - margin)
	var clamped_z: float = clampf(desired_pos.z, margin, map_depth_m - margin)
	var direct_target := Vector3(clamped_x, from_pos.y, clamped_z)

	var from_sev: Dictionary = _compute_static_block_severity(from_pos, radius)
	var origin_blocked: bool = bool(from_sev["is_blocked"])

	var move_len: float = Vector2(clamped_x - from_pos.x, clamped_z - from_pos.z).length()
	var max_push_dist: float = maxf(move_len * 2.5, radius * 1.15)

	var target := direct_target
	for _iter in range(3):
		var push: Vector2 = _compute_push_out(target, radius, dynamic_obstacles)
		if push.length_squared() < 1e-6:
			break
		target.x = clampf(target.x + push.x, margin, map_width_m - margin)
		target.z = clampf(target.z + push.y, margin, map_depth_m - margin)

	# Smoothly clamp total depenetration shift against degenerate overlapping colliders
	var adj := Vector2(target.x - clamped_x, target.z - clamped_z)
	if adj.length() > max_push_dist:
		adj = adj.normalized() * max_push_dist
		target.x = clampf(clamped_x + adj.x, margin, map_width_m - margin)
		target.z = clampf(clamped_z + adj.y, margin, map_depth_m - margin)

	# Escape-from-blocked guarantee: never freeze an actor that spawned/teleported inside a blocked zone
	if origin_blocked:
		var target_sev: Dictionary = _compute_static_block_severity(target, radius)
		if not bool(target_sev["is_blocked"]):
			target.y = get_ground_height(target.x, target.z, from_pos.y)
			return target

		var direct_sev: Dictionary = _compute_static_block_severity(direct_target, radius)
		if not bool(direct_sev["is_blocked"]):
			direct_target.y = get_ground_height(direct_target.x, direct_target.z, from_pos.y)
			return direct_target

		var target_better: bool = _is_severity_strictly_better(target_sev, from_sev)
		var direct_better: bool = _is_severity_strictly_better(direct_sev, from_sev)
		if target_better and (not direct_better or _is_severity_strictly_better(target_sev, direct_sev)):
			target.y = get_ground_height(target.x, target.z, from_pos.y)
			return target
		if direct_better:
			direct_target.y = get_ground_height(direct_target.x, direct_target.z, from_pos.y)
			return direct_target

		# Deep inside uniform blocked zone or walking parallel along edge: allow sliding directly out
		var direct_not_worse: bool = (
			int(direct_sev["terrain_blocked_count"]) <= int(from_sev["terrain_blocked_count"]) and
			float(direct_sev["static_pen"]) <= float(from_sev["static_pen"]) + 1e-3
		)
		var escape_pos: Vector3 = direct_target if direct_not_worse else target
		escape_pos.y = get_ground_height(escape_pos.x, escape_pos.z, from_pos.y)
		return escape_pos

	# Normal case (origin unblocked): verify final target does not cross into solid terrain block or static collider
	if not is_position_blocked(target, radius):
		target.y = get_ground_height(target.x, target.z, from_pos.y)
		return target

	# Fallback 1: half-step along depenetrated slide direction
	var half_slide := Vector3(lerpf(from_pos.x, target.x, 0.5), from_pos.y, lerpf(from_pos.z, target.z, 0.5))
	if not is_position_blocked(half_slide, radius):
		half_slide.y = get_ground_height(half_slide.x, half_slide.z, from_pos.y)
		return half_slide

	# Fallback 2: axis-aligned tangent slide for sharp V-corners / narrow notches
	var slide_x := Vector3(clamped_x, from_pos.y, from_pos.z)
	var can_x: bool = absf(clamped_x - from_pos.x) > 1e-4 and not is_position_blocked(slide_x, radius)
	var slide_z := Vector3(from_pos.x, from_pos.y, clamped_z)
	var can_z: bool = absf(clamped_z - from_pos.z) > 1e-4 and not is_position_blocked(slide_z, radius)
	if can_x and can_z:
		if absf(clamped_x - from_pos.x) >= absf(clamped_z - from_pos.z):
			slide_x.y = get_ground_height(slide_x.x, slide_x.z, from_pos.y)
			return slide_x
		slide_z.y = get_ground_height(slide_z.x, slide_z.z, from_pos.y)
		return slide_z
	if can_x:
		slide_x.y = get_ground_height(slide_x.x, slide_x.z, from_pos.y)
		return slide_x
	if can_z:
		slide_z.y = get_ground_height(slide_z.x, slide_z.z, from_pos.y)
		return slide_z

	# Fallback 3: partial step toward desired position
	var mid := Vector3(lerpf(from_pos.x, clamped_x, 0.35), from_pos.y, lerpf(from_pos.z, clamped_z, 0.35))
	if not is_position_blocked(mid, radius):
		mid.y = get_ground_height(mid.x, mid.z, from_pos.y)
		return mid

	return Vector3(from_pos.x, get_ground_height(from_pos.x, from_pos.z, from_pos.y), from_pos.z)

## Dynamic Z-cylinder + angular melee arc hit test (port of ActorInstanceCollisionDetection).
func check_melee_arc(attacker_pos: Vector3, forward_dir: Vector3, range_m: float, half_angle_deg: float, candidates: Array) -> Array:
	var fwd := Vector2(forward_dir.x, forward_dir.z)
	if fwd.length_squared() < 1e-6:
		fwd = Vector2(0.0, 1.0)
	else:
		fwd = fwd.normalized()

	var cos_half: float = cos(deg_to_rad(clampf(half_angle_deg, 1.0, 180.0)))
	var scored: Array[Dictionary] = []

	for cand in candidates:
		if not _is_candidate_alive(cand):
			continue
		var cpos: Vector3 = _get_candidate_pos(cand)
		var cradius: float = _get_candidate_radius(cand)
		# Dynamic vertical cylinder check
		if absf(cpos.y - attacker_pos.y) > 2.8:
			continue
		var delta_2d := Vector2(cpos.x - attacker_pos.x, cpos.z - attacker_pos.z)
		var dist: float = delta_2d.length()
		var eff_range: float = range_m + cradius
		if dist > eff_range:
			continue
		# Point-blank overlap always hits; otherwise verify cone dot product
		if dist > maxf(0.35, cradius * 0.8):
			var dir_2d: Vector2 = delta_2d / dist
			if dir_2d.dot(fwd) < cos_half:
				continue
		scored.append({"cand": cand, "dist": dist})

	scored.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["dist"]) < float(b["dist"]))
	var result: Array = []
	for entry in scored:
		result.append(entry["cand"])
	return result


## AoE splash sphere / cylinder hit test.
func check_splash_sphere(center: Vector3, radius_m: float, candidates: Array) -> Array:
	var scored: Array[Dictionary] = []
	for cand in candidates:
		if not _is_candidate_alive(cand):
			continue
		var cpos: Vector3 = _get_candidate_pos(cand)
		var cradius: float = _get_candidate_radius(cand)
		if absf(cpos.y - center.y) > maxf(3.5, radius_m):
			continue
		var dx: float = cpos.x - center.x
		var dz: float = cpos.z - center.z
		var dist: float = sqrt(dx * dx + dz * dz)
		if dist <= radius_m + cradius:
			scored.append({"cand": cand, "dist": dist})

	scored.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["dist"]) < float(b["dist"]))
	var result: Array = []
	for entry in scored:
		result.append(entry["cand"])
	return result


static func _is_candidate_alive(cand: Variant) -> bool:
	if cand == null:
		return false
	if cand is Dictionary:
		return not bool((cand as Dictionary).get("is_dead", false))
	if cand is Object:
		if not is_instance_valid(cand):
			return false
		var dead_v: Variant = (cand as Object).get(&"is_dead")
		if dead_v != null and bool(dead_v):
			return false
		return true
	return false


static func _get_candidate_pos(cand: Variant) -> Vector3:
	if cand is Node3D:
		return (cand as Node3D).global_position
	if cand is Dictionary:
		var d: Dictionary = cand
		if d.has("pos"):
			return d["pos"]
		if d.has("global_position"):
			return d["global_position"]
	return Vector3.ZERO


static func _get_candidate_radius(cand: Variant) -> float:
	if cand is Dictionary:
		return float((cand as Dictionary).get("collision_radius", 0.55))
	if cand is Object:
		var r_v: Variant = (cand as Object).get(&"collision_radius")
		if r_v != null:
			return float(r_v)
	return 0.55
