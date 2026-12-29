function deflate(source, stride)
	local size = buffer.len(source)
	local output = buffer.create(size + size // 8 + 64)
	local position, bits, bitCount = 2, 0, 0
	buffer.writeu16(output, 0, 0x0178)

	local function write(value, count)
		bits += value * 2 ^ bitCount
		bitCount += count
		while bitCount >= 8 do
			buffer.writeu8(output, position, bits % 256)
			bits //= 256
			bitCount -= 8
			position += 1
		end
	end

	local function reverse(value, count)
		local reversed = 0
		for _ = 1, count do
			reversed = reversed * 2 + value % 2
			value //= 2
		end
		return reversed
	end

	local codes, lengths = {}, {}
	for symbol = 0, 285 do
		local code, count
		if symbol < 144 then
			code, count = 48 + symbol, 8
		elseif symbol < 256 then
			code, count = 256 + symbol, 9
		elseif symbol < 280 then
			code, count = symbol - 256, 7
		else
			code, count = symbol - 88, 8
		end
		codes[symbol], lengths[symbol] = reverse(code, count), count
	end

	local matches = {}
	local base = 3
	for symbol = 257, 284 do
		local extra = math.max((symbol - 261) // 4, 0)
		for offset = 0, 2 ^ extra - 1 do
			matches[base + offset] = { symbol, offset, extra }
		end
		base += 2 ^ extra
	end
	matches[258] = { 285, 0, 0 }

	local function distanceCode(distance)
		if distance <= 4 then
			return { distance, reverse(distance - 1, 5), 0, 0 }
		end
		local extra = math.floor(math.log(distance - 1, 2)) - 1
		local half = (distance - 1) // 2 ^ extra
		return { distance, reverse(extra * 2 + half, 5), (distance - 1) % 2 ^ extra, extra }
	end

	local distances = { distanceCode(3), distanceCode(stride) }

	local function matchLength(index, distance)
		local limit = math.min(258, size - index)
		local length = 0
		while length + 4 <= limit and buffer.readu32(source, index + length) == buffer.readu32(source, index + length - distance) do
			length += 4
		end
		while length < limit and buffer.readu8(source, index + length) == buffer.readu8(source, index + length - distance) do
			length += 1
		end
		return length
	end

	write(3, 3)
	local index, steps = 0, 0
	while index < size do
		local best, bestDistance = 0, nil
		for _, distance in ipairs(distances) do
			if index >= distance[1] then
				local length = matchLength(index, distance[1])
				if length > best then
					best, bestDistance = length, distance
				end
			end
		end
		if best >= 4 then
			local match = matches[best]
			write(codes[match[1]], lengths[match[1]])
			write(match[2], match[3])
			write(bestDistance[2], 5)
			write(bestDistance[3], bestDistance[4])
			index += best
		else
			local byte = buffer.readu8(source, index)
			write(codes[byte], lengths[byte])
			index += 1
		end
		steps += 1
		if steps % 500 == 0 then
			breathe()
		end
	end
	write(codes[256], lengths[256])
	if bitCount > 0 then
		write(0, 8 - bitCount)
	end

	local low, high = 1, 0
	for start = 0, size - 1, 3800 do
		for offset = start, math.min(start + 3800, size) - 1 do
			low += buffer.readu8(source, offset)
			high += low
		end
		low %= 65521
		high %= 65521
		breathe()
	end
	buffer.writeu32(output, position, bit32.byteswap(high * 65536 + low))
	return buffer.readstring(output, 0, position + 4)
end

function pngChunk(kind, content)
	local body = kind .. content
	local crc = 0xFFFFFFFF
	for index = 1, #body do
		crc = bit32.bxor(crc, string.byte(body, index))
		for _ = 1, 8 do
			crc = if crc % 2 == 1 then bit32.bxor(crc // 2, 0xEDB88320) else crc // 2
		end
		if index % 2000 == 0 then
			breathe()
		end
	end
	return string.pack(">I4", #content) .. body .. string.pack(">I4", bit32.bnot(crc))
end
