# Lumen UI

Библиотека интерфейса для Roblox (Luau). Только UI.

## Подключение
1. Создайте публичный репозиторий на GitHub и загрузите `Lumen.lua` в корень ветки `main`.
2. В своём скрипте подключите библиотеку по raw-ссылке:

```lua
local URL = "https://raw.githubusercontent.com/USER/REPO/main/Lumen.lua"
local Lumen = loadstring(game:HttpGet(URL))()

local Window = Lumen:CreateWindow({ Title = "Lumen" })
local Tab = Window:AddTab({ Name = "Главная", Icon = "home" })
local Section = Tab:AddSection({ Name = "Секция", Side = "Left" })
Section:AddToggle({ Name = "Пример", Callback = print })
```

Полный пример лежит в `Example.lua`. Меню скрывается по `RightShift`.

Интерфейс помещается в `CoreGui`, если у окружения есть к нему доступ, иначе в `PlayerGui`
(см. `Window.Mount`). Использование инжекторов нарушает правила Roblox и может привести к бану.

## Окно
```lua
local Window = Lumen:CreateWindow({
    Title = "Lumen", SubTitle = "demo", Icon = "sparkles", Footer = "текст",
    Size = Vector2.new(640, 460), ToggleKey = Enum.KeyCode.RightShift,
    Accent = Color3.fromRGB(232, 121, 196),
})
local Tab = Window:AddTab({ Name = "Главная", Icon = "home" })
local Section = Tab:AddSection({ Name = "Секция", Icon = "star", Side = "Left" }) -- или "Right"
```
Методы окна: `Toggle()`, `SetOpen(bool)`, `SetMinimized(bool)`, `SelectTab(tab)`, `AddSettingsTab()`.

## Элементы
| Метод | Параметры (кроме `Name`) | Callback получает |
|---|---|---|
| `AddToggle` | `Default`, `Flag`, `Tooltip` | `bool` |
| `AddSlider` | `Min`, `Max`, `Default`, `Step`, `Suffix`, `Flag` | `number` |
| `AddDropdown` | `Options`, `Default`, `Multi`, `Flag` | строка или список |
| `AddColorPicker` | `Default`, `Alpha` (1 = непрозрачный), `Flag` | `Color3, alpha` |
| `AddKeybind` | `Default`, `Mode` (`Toggle`/`Hold`/`Press`), `OnChanged`, `Flag` | `bool` |
| `AddTextbox` | `Default`, `Placeholder`, `Numeric`, `Flag` | строка |
| `AddButton` | `Icon`, `Tooltip` | — |
| `AddLabel(text)` | | |
| `AddParagraph` | `Title`, `Text` | |
| `AddDivider()` | | |

У переключателя можно добавить кнопки справа: `toggle:AddColorPicker({...})`, `toggle:AddKeybind({...})`.

## Общие методы элементов
```lua
element:Get()
element:Set(value)            -- Set(value, true) — без вызова callback
element:OnChanged(function(value) end)
element:SetVisible(false)
element:SetName("Новое имя")
dropdown:SetOptions({ "A", "B" })
colorPicker:Set(Color3.new(1, 0, 0), 0.5)
```
Для color picker «тихий» вызов: `colorPicker:Set(color, alpha, true)`.

## Библиотека
```lua
Lumen.Flags.volume                       -- текущее значение по Flag
Lumen:Notify({ Title = "", Text = "", Type = "Success", Duration = 4 }) -- Info / Success / Warning / Error
Lumen:SetAccent(Color3.fromRGB(90, 160, 255))
Lumen:SetTheme({ Background = Color3.fromRGB(10, 10, 10) })
local json = Lumen:GetConfig()           -- строка JSON
Lumen:LoadConfig(json)                   -- true / false
Lumen.OnUnload = function() end
Lumen:Unload()
```
Конфиг — это строка JSON, её можно скопировать из вкладки настроек.

## Иконки
Встроенные имена (Lucide): x, minus, check, chevron-down, chevron-right, search, settings, sliders-horizontal,
palette, eye, home, user, users, globe, keyboard, info, bell, triangle-alert, circle-check, circle-x, sparkles,
zap, shield, star, heart, folder, save, download, upload, trash-2, copy, refresh-cw, power, moon, sun, music,
volume-2, map, camera, gamepad-2, monitor, layout-grid, list, pencil, lock, unlock, play, pause, plus, wrench,
code, terminal, flame, leaf, gem, crown, swords, target, crosshair, move, mouse-pointer-2, clipboard, type.
Вместо имени можно передать свой `rbxassetid://...`.

Лицензии иконок: Lucide — ISC (части Feather — MIT), пакет latte-soft/lucide-roblox — MIT.
