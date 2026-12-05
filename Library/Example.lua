local URL = "https://raw.githubusercontent.com/ItsCube-Win/Assets/refs/heads/main/Library/Lumen.gg"

local Lumen = loadstring(game:HttpGet(URL))()

local Window = Lumen:CreateWindow({
	Title = "Lumen",
	SubTitle = "demo",
	Icon = "sparkles",
	Size = Vector2.new(640, 460),
	Resizable = true, -- тянуть за правые уголки
	MinSize = Vector2.new(500, 320),
	ToggleKey = Enum.KeyCode.RightShift,
	Footer = "RightShift — скрыть меню",
	Theme = "Sakura", -- Sakura, Ocean, Mint, Amber, Mono
	Animation = "Unfold", -- Unfold, Slide, Zoom
	Backdrop = true, -- затемнение фона
	Blur = true, -- размытие фона
	Snow = { Count = 80, Speed = 1, Wind = 0.3 }, -- false, чтобы выключить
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

local Extra = Main:AddSection({ Name = "Дополнительно", Icon = "wrench", Side = "Left", Collapsed = true })

local progress = Extra:AddProgressBar({ Name = "Прогресс", Default = 25, Suffix = "%" })

Extra:AddButton({
	Name = "Добавить 25%",
	Icon = "plus",
	Callback = function()
		progress:Set(progress:Get() >= 100 and 0 or progress:Get() + 25)
	end,
})

local locked = Extra:AddSlider({ Name = "Зависимый слайдер", Min = 0, Max = 10, Default = 5 })
locked:SetEnabled(false)

Extra:AddToggle({
	Name = "Разблокировать слайдер",
	Callback = function(on)
		locked:SetEnabled(on)
	end,
})

Extra:AddButton({
	Name = "Открыть диалог",
	Icon = "info",
	Callback = function()
		Window:Dialog({
			Title = "Сбросить настройки?",
			Text = "Все элементы с Flag вернутся к значениям по умолчанию.",
			Buttons = {
				{ Text = "Отмена" },
				{
					Text = "Сбросить",
					Primary = true,
					Callback = function()
						Lumen:ResetConfig()
					end,
				},
			},
		})
	end,
})

Lumen:OnFlagChanged(function(flag, value)
	print("Изменён", flag, value)
end)

---------------------------------------------------------------- Настройки
Window:AddSettingsTab()

Lumen.OnUnload = function()
	print("Интерфейс выгружен")
end

Lumen:Notify({ Title = "Lumen", Text = "Интерфейс загружен", Type = "Info" })
