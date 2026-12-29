Gui.russianPatterns = {
	{ "^([%d.]+%%), (%d+)h (%d+)m$", "%1, %2ч %3м" },
	{ "^([%d.]+%%), (%d+)m$", "%1, %2м" },
	{ "^Field (%d)$", "Поле %1" },
	{ "^Planter (%d)$", "Плантер %1" },
	{ "^Cycle (%d)$", "Цикл %1" },
	{ "^Pool (%d+)$", "Группа %1" },
	{ "^Pool (%d+): (%d+) Mod%(s%)$", "Группа %1: модов %2" },
	{ "^Auto Progression %((.+)%)$", "Авто прогресс (%1)" },
	{ "^No path found %((.+)%)$", "Путь не найден (%1)" },
	{ "^Found in (.+)$", "Найдено на %1" },
	{ "^(.+) Puffshroom %(lvl: (.+)%): Found in (.+)$", "Гриб %1 (ур. %2) найден на %3" },
	{ "^Failed to open (.+) dialog$", "Не удалось открыть диалог %1" },
	{ "^Failed to open (.+)$", "Не удалось открыть %1" },
	{ "^Failed to move to (.+)$", "Не удалось дойти до %1" },
	{ "^Failed to activate (.+)$", "Не удалось активировать %1" },
	{ "^Failed to harvest (.+)$", "Не удалось собрать %1" },
	{ "^Failed to buy (.+)$", "Не удалось купить %1" },
	{ "^Failed to hatch (.+)$", "Не удалось вывести %1" },
	{ "^Failed to find planter ID for (.+)$", "Не найден ID плантера %1" },
	{ "^Failed to find egg type for (.+)$", "Не найден предмет %1" },
	{ "^Failed to get info for (.+) Level: (.+) Round: (.+)$", "Нет данных: %1, уровень %2, раунд %3" },
	{ "^No field found for (.+) or field not unlocked$", "Нет поля для %1 или оно закрыто" },
	{ "^(.+) is not owned$", "%1 ещё не куплено" },
	{ "^Doing (.+)$", "Делает %1" },
	{ "^Found (.+) Star Amulet$", "Найден %1 Star Amulet" },
	{ "^Discarding (.+) with (.+) potential$", "Выбрасывает %1, потенциал %2" },
	{ "^Discarding (.+)$", "Выбрасывает %1" },
	{ "^Purchased (.+) with (.+) potential$", "Куплено: %1, потенциал %2" },
	{ "^Buying (.+) from (.+)$", "Покупает %1 в %2" },
	{ "^Purchasing (.+)$", "Покупает %1" },
	{ "^Missing (.+)$", "Не хватает %1" },
	{ "^Donating (.+)$", "Жертвует %1" },
	{ "^Harvesting (.+) in (.+)$", "Собирает %1 на %2" },
	{ "^Planting sprout in (.+)$", "Сажает росток на %1" },
	{ "^Planting (.+) in (.+)$", "Сажает %1 на %2" },
	{ "^Killing gold cogmowers in (.+)$", "Убивает Gold Cogmowers на %1" },
	{ "^Killing cogmowers in (.+)$", "Убивает Cogmowers на %1" },
	{ "^Killing (.+) in (.+)$", "Убивает %1 на %2" },
	{ "^Claiming (.+)$", "Забирает %1" },
	{ "^Locking upgrade (.+)$", "Не берёт улучшение %1" },
	{ "^Upgrading (.+) to level (.+)$", "Улучшает %1 до уровня %2" },
	{ "^Hatching (.+) Bee at cell (.+)$", "Выводит %1 Bee в ячейке %2" },
	{ "^Applying royal jelly to cell (.+)$", "Royal Jelly в ячейку %1" },
	{ "^Delivering Present to (.+)$", "Относит Present к %1" },
	{ "^Farming badge in (.+)$", "Фармит бейдж на %1" },
	{ "^Using Royal Jelly on bee at (.+)$", "Royal Jelly для пчелы %1" },
	{ "^Using ([^:]+)$", "Использует %1" },
	{ "^Feeding (.+) to bee at (.+)$", "Кормит %1 пчелу %2" },
	{ "^Sharing jelly beans with (.+) in (.+)$", "Делится Jelly Beans с %1 на %2" },
	{ "^Defeating (.+)$", "Убивает %1" },
	{ "^Equipping (.+) %(Last Tool%)$", "Надевает %1 (последний инструмент)" },
	{ "^Equipping (.+)$", "Надевает %1" },
	{ "^Collecting rage tokens from (.+)$", "Собирает Rage Tokens с %1" },
	{ "^Collecting duped tokens in (.+)$", "Собирает Duped Tokens на %1" },
	{ "^Collecting pollen in (.+)$", "Собирает пыльцу на %1" },
	{ "^Collecting goo in (.+)$", "Собирает Goo на %1" },
	{ "^Collecting (%a+) petals in (.+)$", "Собирает лепестки (%1) на %2" },
	{ "^Collecting petals in (.+)$", "Собирает лепестки на %1" },
	{ "^Collecting (.+) in (.+)$", "Собирает %1 на %2" },
	{ "^Auto (.+) is still running$", "Авто %1 ещё работает" },
	{ "^Auto Kill (.+)$", "Убивать %1" },
	{ "^Auto ([^:]+)$", "Авто %1" },
	{ "^Farm ([^:]+)$", "Фармить %1" },
	{ "^Not enough (.+)$", "Не хватает: %1" },
	{ "^Are you sure you want to delete%sconfig (.+)%?$", "Точно удалить конфиг\n%1?" },
	{ "^Created config (.+)$", "Создан конфиг %1" },
	{ "^Deleted config (.+)$", "Удалён конфиг %1" },
	{ "^Exported config (.+) to clipboard$", "Конфиг %1 скопирован" },
	{ "^Imported config as (.+)$", "Конфиг загружен как %1" },
	{ "^Renamed config to (.+)$", "Новое название: %1" },
	{ "^Set autoload for (.+) to (.+)$", "Автозагрузка %1: %2" },
	{ "^Copied custom pattern (.+)$", "Скопирован паттерн %1" },
	{ "^Deleted custom pattern (.+)$", "Удалён паттерн %1" },
	{ "^Loaded custom pattern (.+)$", "Загружен паттерн %1" },
	{ "^Pattern with name (.+) already exists$", "Паттерн %1 уже есть" },
	{ "^Failed to hook function:%s(.+)$", "Не удалось подключить функцию:\n%1" },
	{ "^Killing (.+)$", "Убивает %1" },
	{ "^Fighting (.+)$", "Дерётся с %1" },
	{ "^Farming (.+) sprout$", "Фармит росток (%1)" },
	{ "^(.+) Puffshroom %(lvl (.+)%)$", "Фармит гриб %1 (ур. %2)" },
	{ "^Getting (.+)$", "Берёт %1" },
	{ "^Harvesting (.+)$", "Собирает %1" },
	{ "^Planting (.+)$", "Сажает %1" },
	{ "^Collecting (.+)$", "Собирает %1" },
	{ "^Crafting (.+)$", "Крафтит %1" },
	{ "^Condensing (.+)$", "Конденсирует %1" },
	{ "^Talking to (.+)$", "Говорит с %1" },
	{ "^Buying (.+)$", "Покупает %1" },
}

for text, translation in pairs(table.clone(Gui.russian)) do
	Gui.russian[string.gsub(text, "\n", " ")] = translation
end

function Gui.FindTranslation(text)
	if Gui.russian[text] then
		return Gui.russian[text]
	end
	for _, entry in ipairs(Gui.russianPatterns) do
		if string.find(text, entry[1]) then
			return (string.gsub(text, entry[1], entry[2]))
		end
	end
end

function Gui.Translate(text)
	if Settings.misc.language ~= "Russian" or type(text) ~= "string" then
		return text
	end
	local consolePrefix = string.match(text, "^%[[%d:]+%] %[%a+%] ")
	local prefix = consolePrefix or string.match(text, "^%s*\226\156\147%s*") or string.match(text, "^%s+%d+%. ") or string.match(text, "^%s*")
	local body = string.sub(text, #prefix + 1)
	local translated = Gui.FindTranslation(body)
	if not translated then
		local title, value = string.match(body, "^(.-): (.+)$")
		if not title then
			return text
		end
		translated = (Gui.FindTranslation(title) or title) .. ": " .. (Gui.FindTranslation(value) or value)
	end
	return prefix .. (consolePrefix and string.gsub(translated, "\n", " ") or translated)
end

function Gui.SetText(object, text, property)
	local texts = Gui.texts
	local entry = texts[object]
	if not entry then
		entry = { property = property or "Text" }
		texts[object] = entry
		object.Destroying:Connect(function()
			texts[object] = nil
		end)
	end
	entry.text = text
	object[entry.property] = Gui.Translate(text)
end

function Gui.GetText(object)
	local entry = Gui.texts[object]
	return entry and entry.text or object.Text
end

function Gui.RefreshTexts()
	for object, entry in pairs(Gui.texts) do
		object[entry.property] = Gui.Translate(entry.text)
	end
end

function Gui.LowerText(text)
	text = string.gsub(string.lower(text), "\208([\144-\175])", function(letter)
		local code = string.byte(letter)
		return code < 160 and "\208" .. string.char(code + 32) or "\209" .. string.char(code - 32)
	end)
	return (string.gsub(text, "\208\129", "\209\145"))
end

function Gui.MatchesSearch(text, query)
	query = Gui.LowerText(query)
	return string.find(Gui.LowerText(text), query, 1, true) ~= nil
		or string.find(Gui.LowerText(Gui.Translate(text)), query, 1, true) ~= nil
end
