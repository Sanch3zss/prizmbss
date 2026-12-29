colors = Report.colors
fonts, pictures = nil, nil
lastBreath = 0

function breathe()
	if os.clock() - lastBreath > 0.006 then
		task.wait()
		lastBreath = os.clock()
	end
end

function decodeBase64(text)
	local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local values = {}
	for index = 1, 64 do
		values[string.byte(alphabet, index)] = index - 1
	end
	local bytes = buffer.create(#text // 4 * 3)
	local size = 0
	for index = 1, #text, 4 do
		local a, b, c, d = string.byte(text, index, index + 3)
		local group = values[a] * 262144 + values[b] * 4096 + (values[c] or 0) * 64 + (values[d] or 0)
		buffer.writeu8(bytes, size, group // 65536)
		buffer.writeu8(bytes, size + 1, group // 256 % 256)
		buffer.writeu8(bytes, size + 2, group % 256)
		size += if values[d] then 3 elseif values[c] then 2 else 1
	end
	return bytes, size
end

function loadFont(text)
	local bytes, size = decodeBase64(text)
	local glyphs = {}
	local offset = 0
	while offset < size do
		local width, height = buffer.readu8(bytes, offset + 1), buffer.readu8(bytes, offset + 2)
		glyphs[buffer.readu8(bytes, offset)] = {
			bytes = bytes, start = offset + 7, width = width, height = height,
			x = buffer.readi8(bytes, offset + 3), y = buffer.readi8(bytes, offset + 4),
			advance = buffer.readu16(bytes, offset + 5) / 64,
		}
		offset += 7 + (width * height + 1) // 2
	end
	return glyphs
end

function loadPictures(text)
	local bytes, size = decodeBase64(text)
	local list = {}
	local offset = 0
	while offset < size do
		local width = buffer.readu8(bytes, offset + 8)
		local palette = {}
		for index = 0, 15 do
			local place = offset + 9 + index * 3
			palette[index] = { buffer.readu8(bytes, place), buffer.readu8(bytes, place + 1), buffer.readu8(bytes, place + 2) }
		end
		list[string.format("%d", buffer.readf64(bytes, offset))] = { bytes = bytes, start = offset + 57, width = width, palette = palette }
		offset += 57 + width * width // 2
	end
	return list
end
