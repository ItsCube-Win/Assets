-- Замените USER и REPO на свои. Репозиторий должен быть публичным.
local URL = "https://raw.githubusercontent.com/ItsCube-Win/Assets/refs/heads/main/Library/Lumen.gg"

local Lumen = loadstring(game:HttpGet(URL))()

local Window = Lumen:CreateWindow({
	Title = "Lumen",
	SubTitle = "demo",
	Icon = "sparkles",
	Size = Vector2.new(640, 460),
	ToggleKey = Enum.KeyCode.RightShift,
	Footer = "RightShift — скрыть меню",
})

---------------------------------------------------------------- Главная
local Main = Window:AddTab({ Name = "Главная", Icon = "home" })
local General = Main:AddSection({ Name = "Элементы", Icon = "layout-grid", Side = "Left" })

local music = General:AddToggle({
	Name = "Музыка",
	Flag = "music",
	Default = true,
	Tooltip = "Подсказка при наведении",
	Callback = function(on)
		print("Музыка:", on)
	end,
})
music:AddKeybind({ Default = Enum.KeyCode.M, Mode = "Toggle", Flag = "musicKey" })

General:AddSlider({
	Name = "Громкость",
	Flag = "volume",
	Min = 0,
	Max = 100,
	Default = 60,
	Step = 1,
	Suffix = "%",
	Callback = function(value)
		print("Громкость:", value)
	end,
})

General:AddDropdown({
	Name = "Качество",
	Flag = "quality",
	Options = { "Низкое", "Среднее", "Высокое", "Ультра" },
	Default = "Высокое",
	Callback = print,
})

General:AddDropdown({
	Name = "Элементы HUD",
	Flag = "hud",
	Multi = true,
	Options = { "Миникарта", "Чат", "Квесты", "Инвентарь" },
	Default = { "Миникарта", "Чат" },
	Callback = function(list)
		print(table.concat(list, ", "))
	end,
})

General:AddTextbox({
	Name = "Никнейм в меню",
	Placeholder = "введите текст",
	Flag = "nickname",
	Callback = print,
})

local Look = Main:AddSection({ Name = "Цвета", Icon = "palette", Side = "Right" })

Look:AddColorPicker({
	Name = "Цвет освещения",
	Flag = "ambient",
	Default = Color3.fromRGB(120, 140, 255),
	Alpha = 1,
	Callback = function(color)
		game:GetService("Lighting").Ambient = color
	end,
})

local tint = Look:AddToggle({ Name = "Подсветка HUD", Flag = "tint" })
tint:AddColorPicker({ Default = Color3.fromRGB(90, 220, 160), Alpha = 0.6, Flag = "tintColor" })

local Actions = Main:AddSection({ Name = "Действия", Icon = "zap", Side = "Right" })

Actions:AddButton({
	Name = "Показать уведомление",
	Icon = "bell",
	Callback = function()
		Lumen:Notify({ Title = "Готово", Text = "Всё работает!", Type = "Success", Duration = 4 })
	end,
})

Actions:AddKeybind({
	Name = "Быстрое действие",
	Default = Enum.KeyCode.G,
	Mode = "Press",
	Callback = function()
		Lumen:Notify({ Title = "Клавиша", Text = "Сработал бинд" })
	end,
})

Actions:AddDivider()
Actions:AddParagraph({ Title = "О библиотеке", Text = "Окно можно перетаскивать за шапку." })

---------------------------------------------------------------- Настройки
Window:AddSettingsTab()

Lumen.OnUnload = function()
	print("Интерфейс выгружен")
end

Lumen:Notify({ Title = "Lumen", Text = "Интерфейс загружен", Type = "Info" })
