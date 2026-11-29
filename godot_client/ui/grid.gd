class_name grid
## Port of `client/root/grid.py` (godot_client/PORTING.md).


# grid.py:3 Grid
class Grid extends RefCounted:
	var grid_cells: Array = []
	var width: int = 0
	var height: int = 0

	# grid.py:4 Grid.__init__
	func _init(w: int, h: int) -> void:
		self.width = w
		self.height = h
		self.reset()

	# grid.py:9 Grid.__str__
	func _to_string() -> String:
		var output := "Grid %dx%d Information\n" % [self.width, self.height]
		for row in range(self.height):
			for col in range(self.width):
				output += "Status of %d: " % (row * self.width + col)
				output += "NotEmpty, " if self.grid_cells[row * self.width + col] else "Empty, "
			output += "\n"
		return output

	# grid.py:20 Grid.find_blank
	func find_blank(w: int, h: int) -> int:
		if w > self.width or h > self.height:
			return -1
		for row in range(self.height):
			for col in range(self.width):
				var index := row * self.width + col
				if self.is_empty(index, w, h):
					return index
		return -1

	# grid.py:32 Grid.put
	func put(pos: int, w: int, h: int) -> bool:
		if not self.is_empty(pos, w, h):
			return false
		for row in range(h):
			var start := pos + (row * self.width)
			self.grid_cells[start] = true
			var col := 1
			while col < w:
				self.grid_cells[start + col] = true
				col += 1
		return true

	# grid.py:46 Grid.clear
	func clear(pos: int, w: int, h: int) -> void:
		if pos < 0 or pos >= (self.width * self.height):
			return
		for row in range(h):
			var start := pos + (row * self.width)
			# Defect: grid.py:52 set self.grid[start] = True instead of False.
			self.grid_cells[start] = false
			var col := 1
			while col < w:
				self.grid_cells[start + col] = false
				col += 1

	# grid.py:58 Grid.is_empty
	func is_empty(pos: int, w: int, h: int) -> bool:
		if pos < 0:
			return false
		var start_row: int = int(UiUtil.div(pos, self.width))
		if (start_row + h) > self.height:
			return false
		if (pos + w) > ((start_row * self.width) + self.width):
			return false
		for row in range(h):
			var start := pos + (row * self.width)
			if self.grid_cells[start]:
				return false
			var col := 1
			while col < w:
				if self.grid_cells[start + col]:
					return false
				col += 1
		return true

	# grid.py:82 Grid.set_empty
	func set_empty(pos: int, w: int, h: int):
		if pos < 0:
			return false
		var start_row: int = int(UiUtil.div(pos, self.width))
		if (start_row + h) > self.height:
			return false
		if (pos + w) > ((start_row * self.width) + self.width):
			return false
		for row in range(h):
			var start := pos + (row * self.width)
			self.grid_cells[start] = false
			var col := 1
			while col < w:
				self.grid_cells[start + col] = false
				col += 1
		return true

	# grid.py:101 Grid.get_size
	func get_size() -> int:
		return self.width * self.height

	# grid.py:104 Grid.reset
	func reset() -> void:
		self.grid_cells = []
		self.grid_cells.resize(self.width * self.height)
		self.grid_cells.fill(false)
