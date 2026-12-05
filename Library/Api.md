# Lumen UI

Библиотека интерфейса для Roblox (Luau). Только UI.

## Установка
1. Создайте в `ReplicatedStorage` **ModuleScript** с именем `Lumen` и вставьте `Lumen.lua`.
2. Создайте в `StarterPlayer > StarterPlayerScripts` **LocalScript** и вставьте `Example.client.lua`.
3. Нажмите Play. Меню скрывается по `RightShift`.

## Про CoreGui
Библиотека сначала пробует поместить интерфейс в `CoreGui`. Обычному LocalScript в игре Roblox туда доступа не даёт:
это возможно только из плагинов и командной строки Studio. В остальных случаях интерфейс автоматически
уходит в `PlayerGui` и выглядит так же. Где он оказался, видно в `Window.Mount`.
Сторонние инжекторы нарушают правила Roblox и могут привести к бану.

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
Конфиг — это строка: сохраняйте её через свой RemoteEvent и DataStore или копируйте из вкладки настроек.

## Иконки
Встроенные имена (Lucide): x, minus, check, chevron-down, chevron-right, search, settings, sliders-horizontal,
palette, eye, home, user, users, globe, keyboard, info, bell, triangle-alert, circle-check, circle-x, sparkles,
zap, shield, star, heart, folder, save, download, upload, trash-2, copy, refresh-cw, power, moon, sun, music,
volume-2, map, camera, gamepad-2, monitor, layout-grid, list, pencil, lock, unlock, play, pause, plus, wrench,
code, terminal, flame, leaf, gem, crown, swords, target, crosshair, move, mouse-pointer-2, clipboard, type.
Вместо имени можно передать свой `rbxassetid://...`.

Лицензии иконок: Lucide — ISC (части Feather — MIT), пакет latte-soft/lucide-roblox — MIT.
