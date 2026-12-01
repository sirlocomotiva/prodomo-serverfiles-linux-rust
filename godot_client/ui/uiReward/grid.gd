# Port of `client/root/uireward.py` class `Grid` (line 795).
extends RefCounted

var width
var height
var grid


# uireward.py:796 Grid.__init__
func _init(p_width, p_height):
	self.width = p_width
	self.height = p_height
	self.reset()


# uireward.py:800 Grid.find_blank
func find_blank(p_width, p_height):
	if p_width > self.width or p_height > self.height:
		return -1
	for row in range(self.height):
		for col in range(self.width):
			var index = row * self.width + col
			if self.is_empty(index, p_width, p_height):
				return index
	return -1


# uireward.py:809 Grid.put
func put(pos, p_width, p_height):
	if not self.is_empty(pos, p_width, p_height):
		return false
	for row in range(p_height):
		var start = pos + (row * self.width)
		self.grid[start] = true
		var col = 1
		while col < p_width:
			self.grid[start + col] = true
			col += 1
	return true


# uireward.py:820 Grid.clear
func clear(pos, p_width, p_height):
	if pos < 0 or pos >= (self.width * self.height):
		return
	for row in range(p_height):
		var start = pos + (row * self.width)
		# Defect: uireward.py:824 set self.grid[start] = True instead of False.
		self.grid[start] = false
		var col = 1
		while col < p_width:
			self.grid[start + col] = false
			col += 1


# uireward.py:830 Grid.is_empty
func is_empty(pos, p_width, p_height):
	if pos < 0:
		return false
	var row = pos / self.width
	if (row + p_height) > self.height:
		return false
	if (pos + p_width) > ((row * self.width) + self.width):
		return false
	for r in range(p_height):
		var start = pos + (r * self.width)
		if self.grid[start]:
			return false
		var col = 1
		while col < p_width:
			if self.grid[start + col]:
				return false
			col += 1
	return true


# uireward.py:849 Grid.get_size
func get_size():
	return self.width * self.height


# uireward.py:851 Grid.reset
func reset():
	self.grid = []
	self.grid.resize(self.width * self.height)
	self.grid.fill(false)
