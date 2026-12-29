Canvas = {}
Canvas.__index = Canvas

function Canvas.new(width, height)
	local self = setmetatable({ width = width, height = height, stride = width * 3 + 1 }, Canvas)
	self.pixels = buffer.create(self.stride * height)
	self:Rect(0, 0, width, height, "window")
	return self
end

function Canvas:Blend(x, y, color, alpha)
	local offset = y * self.stride + 1 + x * 3
	local pixels = self.pixels
	for channel = 1, 3 do
		local old = buffer.readu8(pixels, offset)
		buffer.writeu8(pixels, offset, old + (color[channel] - old) * alpha + 0.5)
		offset += 1
	end
end

function Canvas:Rect(x, y, width, height, colorName)
	if width < 1 or height < 1 then
		return
	end
	local pixels, color = self.pixels, colors[colorName]
	local first = y * self.stride + 1 + x * 3
	for offset = first, first + (width - 1) * 3, 3 do
		buffer.writeu8(pixels, offset, color[1])
		buffer.writeu8(pixels, offset + 1, color[2])
		buffer.writeu8(pixels, offset + 2, color[3])
	end
	for row = 1, height - 1 do
		buffer.copy(pixels, first + row * self.stride, pixels, first, width * 3)
	end
end

function Canvas:Round(x, y, width, height, radius, colorName)
	self:Rect(x, y + radius, width, height - radius * 2, colorName)
	self:Rect(x + radius, y, width - radius * 2, radius, colorName)
	self:Rect(x + radius, y + height - radius, width - radius * 2, radius, colorName)
	for row = 0, radius - 1 do
		for column = 0, radius - 1 do
			local distance = math.sqrt((radius - column - 0.5) ^ 2 + (radius - row - 0.5) ^ 2)
			local alpha = math.clamp(radius - distance + 0.5, 0, 1)
			if alpha > 0 then
				for _, left in ipairs({ x + column, x + width - 1 - column }) do
					self:Blend(left, y + row, colors[colorName], alpha)
					self:Blend(left, y + height - 1 - row, colors[colorName], alpha)
				end
			end
		end
	end
end

function Canvas:Text(text, x, baseline, fontName, colorName, alignment)
	local font, color = fonts[fontName], colors[colorName]
	local width = 0
	for index = 1, #text do
		local glyph = font[string.byte(text, index)]
		width += if glyph then glyph.advance else 0
	end
	x -= width * (alignment or 0)
	for index = 1, #text do
		local glyph = font[string.byte(text, index)]
		if glyph then
			local left, top = math.round(x) + glyph.x, baseline + glyph.y
			for pixel = 0, glyph.width * glyph.height - 1 do
				local pair = buffer.readu8(glyph.bytes, glyph.start + pixel // 2)
				local alpha = if pixel % 2 == 0 then pair // 16 else pair % 16
				if alpha > 0 then
					self:Blend(left + pixel % glyph.width, top + pixel // glyph.width, color, alpha / 15)
				end
			end
			x += glyph.advance
		end
	end
	return width
end

function Canvas:Picture(id, x, y)
	local picture = pictures[id]
	if not picture then
		return
	end
	for pixel = 0, picture.width * picture.width - 1 do
		local pair = buffer.readu8(picture.bytes, picture.start + pixel // 2)
		local color = picture.palette[if pixel % 2 == 0 then pair // 16 else pair % 16]
		self:Blend(x + pixel % picture.width, y + pixel // picture.width, color, 1)
	end
end

function Canvas:Disc(x, y, radius, hole, slices)
	for row = -radius, radius do
		for column = -radius, radius do
			local distance = math.sqrt(row * row + column * column)
			local alpha = math.min(radius - distance + 0.5, distance - hole + 0.5, 1)
			if alpha > 0 then
				local place = math.atan2(column, -row) / (2 * math.pi) % 1
				local colorName
				for _, slice in ipairs(slices) do
					colorName = slice[2]
					place -= slice[1]
					if place < 0 then
						break
					end
				end
				self:Blend(x + column, y + row, colors[colorName], alpha)
			end
		end
	end
end

function Canvas:Area(x, y, width, height, valueAt, colorAt, shade)
	local tops = {}
	for column = -1, width do
		tops[column] = y + (1 - math.clamp(valueAt(column / (width - 1)), 0, 1)) * (height - 3) + 1.5
	end
	for column = 0, width - 1 do
		local ratio = column / (width - 1)
		local top = tops[column]
		local color = colors[colorAt(ratio)]
		for row = math.ceil(top), y + height - 1 do
			local depth = (row - y) / height
			self:Blend(x + column, row, if shade then shade(1 - depth) else color, 0.42 - depth * 0.36)
		end
		local half = 1.1 * math.sqrt(1 + ((tops[column + 1] - tops[column - 1]) / 2) ^ 2)
		local high, low = math.max(top - half, y), math.min(top + half, y + height)
		local lineColor = if shade then shade(1 - (top - y) / height) else color
		for row = math.floor(high), math.ceil(low) - 1 do
			self:Blend(x + column, row, lineColor, math.min(row + 1, low) - math.max(row, high))
		end
		breathe()
	end
end

function Canvas:Grid(x, y, width, height, ticks, times)
	self:Rect(x, y, width, height, "plot")
	for index, text in ipairs(ticks) do
		local lineY = y + math.round((index - 1) / math.max(#ticks - 1, 1) * (height - 1))
		self:Rect(x, lineY, width, 1, "grid")
		self:Text(text, x - 10, lineY + 5, "tiny", "label", 1)
	end
	for index, text in ipairs(times) do
		local lineX = x + math.round((index - 1) / (#times - 1) * (width - 1))
		self:Rect(lineX, y, 1, height, "grid")
		self:Text(text, lineX, y + height + 21, "tiny", "label", 0.5)
	end
end

function Canvas:Panel(x, y, width, height, title)
	self:Round(x, y, width, height, 8, "panel")
	self:Text(title, x + width // 2, y + 28, "title", "label", 0.5)
end
