# Lumen UI 2.2: справочник API

- [Загрузка](#загрузка)
- [Library](#library)
- [Window](#window)
- [Tab](#tab)
- [Section](#section)
- [Общие методы элементов](#общие-методы-элементов)
- [Элементы](#элементы)
- [Уведомления](#уведомления)
- [Конфиги и флаги](#конфиги-и-флаги)
- [Темы и иконки](#темы-и-иконки)
- [Анимации](#анимации)
- [Снег](#снег)

## Загрузка

```lua
local URL = "https://raw.githubusercontent.com/ItsCube-Win/Assets/refs/heads/main/Library/Lumen.gg"
local Lumen = loadstring(game:HttpGet(URL))()
```

Иерархия: `Library → Window → Tab → Section → Element`.
Одновременно существует одно окно: повторный `CreateWindow` удаляет старое.
Callback-и выполняются в отдельном потоке, ошибка в них выводится через `warn` и не ломает меню.

## Library

### `Lumen:CreateWindow(options) → Window`

| Поле | Тип | По умолчанию | Описание |
|---|---|---|---|
| `Title` | string | `"Lumen"` | Заголовок |
| `SubTitle` | string | `""` | Подпись рядом с заголовком |
| `Icon` | string | `"sparkles"` | Имя иконки или `rbxassetid://` |
| `Footer` | string | `"Lumen UI"` | Текст в подвале |
| `Size` | Vector2 | `640, 460` | Размер окна. На маленьких экранах окно уменьшается |
| `Resizable` | bool | `true` | Можно менять размер, потянув за правый верхний или правый нижний уголок |
| `MinSize` | Vector2 | `500, 320` | Минимальный размер (не больше `Size`) |
| `MaxSize` | Vector2 | — | Максимальный размер. Мышью окно за край экрана не растянуть |
| `ToggleKey` | Enum.KeyCode | `RightShift` | Клавиша открытия и закрытия |
| `Theme` | string | — | Имя готовой темы |
| `Accent` | Color3 | из темы | Акцентный цвет |
| `Animation` | string | `"Unfold"` | `Unfold`, `Slide`, `Zoom` |
| `Backdrop` | bool | `true` | Затемнение фона |
| `Blur` | bool | `true` | Размытие (BlurEffect в Lighting) |
| `Snow` | bool / table | включён | `false` выключает, таблица задаёт [параметры](#снег) |

### Методы

| Метод | Возвращает | Описание |
|---|---|---|
| `Lumen:Notify(options)` | handle | Уведомление |
| `Lumen:GetElement(flag)` | Element / nil | Элемент по Flag |
| `Lumen:SetFlag(flag, value, silent?)` | bool | Установить значение по Flag |
| `Lumen:OnFlagChanged(fn(flag, value))` | функция отписки | Слежение за всеми флагами |
| `Lumen:GetConfig()` | string | Конфиг в JSON |
| `Lumen:LoadConfig(json)` | bool | Применить конфиг |
| `Lumen:ResetConfig()` | — | Вернуть значения по умолчанию |
| `Lumen:SetTheme(table)` | — | Изменить часть цветов темы |
| `Lumen:SetThemePreset(name)` | bool | Применить готовую тему |
| `Lumen:SetAccent(color)` | — | Изменить акцент |
| `Lumen:AddIcon(name, assetId, rectOffset?, rectSize?)` | — | Зарегистрировать свою иконку |
| `Lumen:GetIcons()` | {string} | Список имён иконок |
| `Lumen:Unload(instant?)` | — | Удалить интерфейс. Без `true` проигрывается анимация |

Поля: `Lumen.Flags`, `Lumen.Theme`, `Lumen.Themes`, `Lumen.Window`, `Lumen.Version`.
`Lumen.OnUnload = function() end` вызывается после удаления.

## Window

| Метод | Описание |
|---|---|
| `Window:AddTab({ Name, Icon? })` → Tab | Новая вкладка |
| `Window:AddSettingsTab()` → Tab | Готовые настройки: тема, акцент, анимация, клавиша, снег, конфиг, выгрузка |
| `Window:GetTab(name)` → Tab / nil | Найти вкладку |
| `Window:SetSize(vector2, instant?)` / `GetSize()` | Размер окна. Левый верхний угол остаётся на месте |
| `Window:SetResizable(bool)` | Разрешить или запретить изменение размера мышью |
| `Window:OnResized(fn(size))` | Событие изменения размера (во время перетаскивания вызывается постоянно) |
| `Window:SetSnow(bool)` / `IsSnowEnabled()` | Включить или выключить снег |
| `Window:SetSnowOptions(table)` / `GetSnowOptions()` | [Параметры снега](#снег) |
| `Window:SelectTab(tab)` | Открыть вкладку |
| `Window:Toggle()` | Показать или скрыть |
| `Window:SetOpen(bool, onHidden?)` | `onHidden` вызывается после анимации закрытия |
| `Window:IsOpen()` → bool | |
| `Window:OnOpenChanged(fn(isOpen))` | Событие открытия и закрытия |
| `Window:SetMinimized(bool)` | Свернуть до шапки (игнорируется во время анимации). У свёрнутого окна уголки скрыты |
| `Window:SetAnimation(name)` | `Unfold`, `Slide`, `Zoom` |
| `Window:SetTitle(text)` / `SetSubTitle(text)` / `SetFooter(text)` | Тексты |
| `Window:SetToggleKey(keyCode)` | Клавиша меню. Если есть вкладка настроек, лучше `Lumen:SetFlag("_menuKey", keyCode)` |
| `Window:SetPosition(udim2)` | Позиция верхней середины окна |
| `Window:Center()` | Вернуть в центр |
| `Window:Dialog(options)` → close() | Модальное окно |

Поле `Window.Mount`: `"CoreGui"` или `"PlayerGui"`.

```lua
local close = Window:Dialog({
    Title = "Вы уверены?",
    Text = "Действие нельзя отменить.",
    Buttons = {
        { Text = "Отмена" },
        { Text = "Да", Primary = true, Callback = function() print("да") end },
    },
})
```

## Tab

| Метод | Описание |
|---|---|
| `Tab:AddSection(options)` → Section | Новая секция |
| `Tab:GetSection(name)` → Section / nil | |
| `Tab:Select()` | Открыть вкладку |
| `Tab:SetName(text)` | |
| `Tab:SetVisible(bool)` | Скрыть кнопку вкладки |

Опции секции:

| Поле | По умолчанию | Описание |
|---|---|---|
| `Name` | обязательно | Заголовок |
| `Side` | `"Left"` | `"Left"` или `"Right"` |
| `Icon` | — | Иконка |
| `Collapsible` | `true` | Можно сворачивать кликом по заголовку |
| `Collapsed` | `false` | Свёрнута при создании |

## Section

Методы: `SetName(text)`, `SetVisible(bool)`, `SetCollapsed(bool, instant?)`, `IsCollapsed()`
и методы `Add...` из раздела «Элементы».

## Общие методы элементов

| Метод | Описание |
|---|---|
| `:Get()` | Текущее значение |
| `:Set(value, silent?)` | Новое значение. `silent = true` не вызывает callback |
| `:OnChanged(fn)` → element | Дополнительный слушатель |
| `:SetCallback(fn)` | Заменить callback |
| `:SetName(text)` | Переименовать (у кнопок внутри toggle названия нет) |
| `:SetTooltip(text?)` | Подсказка, `nil` убирает |
| `:SetVisible(bool)` | Показать или скрыть |
| `:SetEnabled(bool)` / `:IsEnabled()` | Заблокировать (не действует на Label, Paragraph, ProgressBar) |
| `:Reset()` | Значение по умолчанию |
| `:Destroy()` | Удалить элемент и его Flag |

Поля: `Type`, `Name`, `Flag`, `Value`, `Default`, `Enabled`, `Instance`.
Блокировка касается действий пользователя: `:Set()` из кода работает и у заблокированного элемента.

Опции `Name`, `Flag`, `Tooltip`, `Callback` одинаковы для интерактивных элементов.

## Элементы

### Toggle
```lua
local t = Section:AddToggle({ Name = "Музыка", Default = false, Flag = "music", Callback = function(on) end })
t:Toggle()
local picker = t:AddColorPicker({ Default = Color3.new(1, 1, 1), Flag = "musicColor" })
local bind = t:AddKeybind({ Default = Enum.KeyCode.M, Mode = "Toggle", Flag = "musicKey" })
```
Callback: `bool`. Привязанный keybind переключает сам toggle.

### Slider
Опции: `Min` (0), `Max` (100), `Step` (1), `Default` (= Min), `Suffix`. Callback: `number`.
```lua
s:SetRange(0, 500)
local min, max = s:GetRange()
```
Значение можно ввести вручную, кликнув по числу.

### Dropdown
Опции: `Options` {string}, `Default`, `Multi` (false). Callback: `string / nil`, а при `Multi` список.

| Метод | Описание |
|---|---|
| `:SetOptions(list)` | Заменить варианты |
| `:AddOption(name)` / `:RemoveOption(name)` | Добавить или удалить вариант (callback не вызывается) |
| `:GetOptions()` | Копия списка |
| `:Open()` / `:Close()` | Раскрыть или закрыть |

### ColorPicker
Опции: `Default` (акцент), `Alpha` (1 = непрозрачный). Callback: `Color3, alpha`.

| Метод | Описание |
|---|---|
| `:Set(color?, alpha?, silent?)` | Цвет и/или прозрачность |
| `:GetAlpha()` | 0..1 |
| `:GetHex()` | `"#RRGGBB"` |
| `:SetHex(hex, silent?)` | `false`, если строка неверная |
| `:Open()` / `:Close()` | |

### Keybind
Опции: `Default` (KeyCode, MouseButton2/3 или nil), `Mode`, `OnChanged(key)`.

| Mode | Callback |
|---|---|
| `Toggle` (по умолчанию) | `true` / `false` по очереди |
| `Hold` | `true` при нажатии, `false` при отпускании |
| `Press` | `true` при каждом нажатии |

Методы: `:SetMode(mode)`, `:GetState()`, `:GetKeyName()`.
`:Set(key)` вызывает `OnChanged` и слушателей `:OnChanged`, а не `Callback`.
В меню: Backspace или Escape очищают клавишу, левый клик отменяет выбор.

### Textbox
Опции: `Default`, `Placeholder`, `Numeric`. Callback: `string`, вызывается при потере фокуса.
Методы: `:Focus()`, `:SetPlaceholder(text)`.

### Button
Опции: `Icon`. Callback без аргументов. Метод: `:Fire()`.

### ProgressBar
```lua
local p = Section:AddProgressBar({ Name = "Загрузка", Max = 100, Default = 0, Suffix = "%" })
p:Set(75)
```
В конфиг не сохраняется.

### Label, Paragraph, Divider
```lua
local l = Section:AddLabel("Текст")
local p = Section:AddParagraph({ Title = "Заголовок", Text = "Описание" })
l:Set("Новый текст")
p:Set("Новое описание")
Section:AddDivider() -- возвращает Frame
```

## Уведомления

```lua
local note = Lumen:Notify({
    Title = "Загрузка",
    Text = "Подождите...",
    Type = "Info",      -- Info, Success, Warning, Error
    Icon = "download",  -- необязательно
    Duration = 5,
})
note:SetTitle("Готово")
note:SetText("Файл получен")
note:Restart(3)   -- запустить таймер заново
note:Dismiss()    -- закрыть сразу
```
Клик по уведомлению закрывает его.

## Конфиги и флаги

Элемент с `Flag` попадает в `Lumen.Flags` и в конфиг. Имена флагов должны быть уникальными.
`Lumen.Flags` только для чтения: чтобы изменить значение, используйте `Lumen:SetFlag`.
Имена `_theme`, `_accent`, `_animation`, `_menuKey`, `_snow`, `_snowCount`, `_snowSpeed`, `_snowWind`, `_snowColor` заняты вкладкой настроек.

```lua
local json = Lumen:GetConfig()
Lumen:LoadConfig(json)

local unsubscribe = Lumen:OnFlagChanged(function(flag, value) print(flag, value) end)
unsubscribe()
```

## Темы и иконки

Готовые темы: `Sakura`, `Ocean`, `Mint`, `Amber`, `Mono`.
Ключи темы: `Accent`, `Background`, `Surface`, `Element`, `ElementHover`, `Stroke`, `Text`, `SubText`.

```lua
Lumen:SetThemePreset("Ocean")
Lumen:SetTheme({ Background = Color3.fromRGB(8, 8, 8) })

Lumen.Themes.Cherry = table.clone(Lumen.Themes.Sakura) -- своя тема, добавлять до AddSettingsTab
Lumen.Themes.Cherry.Accent = Color3.fromRGB(220, 60, 90)

Lumen:AddIcon("logo", 1234567890)                                  -- целая картинка
Lumen:AddIcon("sprite", 1234567890, Vector2.new(48, 0), 48)        -- часть спрайт-листа
```

Встроенные иконки: `print(table.concat(Lumen:GetIcons(), ", "))`.

## Анимации

| Стиль | Появление | Исчезновение |
|---|---|---|
| `Unfold` | Линия растягивается в ширину, окно раскрывается из центра | Сворачивается в линию и схлопывается |
| `Slide` | Выезжает снизу | Уезжает вниз |
| `Zoom` | Увеличивается с отскоком | Уменьшается |

Во всех стилях при открытии выезжают шапка, подвал и колонки, плавно появляются затемнение и размытие.
Свои анимации есть у вкладок, секций, всплывающих окон, диалогов, уведомлений и круглой кнопки открытия.

## Снег

Снег идёт за окном, плавно появляется при открытии меню и гаснет при закрытии.

| Параметр | По умолчанию | Описание |
|---|---|---|
| `Enabled` | `true` | Включён |
| `Count` | `80` | Количество, 0..300 |
| `Speed` | `1` | Множитель скорости падения |
| `Wind` | `0.3` | Ветер: плюс вправо, минус влево |
| `MinSize` / `MaxSize` | `6` / `22` | Размер снежинок в пикселях |
| `Opacity` | `0.9` | Непрозрачность, 0..1 |
| `Color` | белый | Цвет |
| `Image` | градиент `8119252523` | Картинка снежинки |

```lua
Window:SetSnowOptions({ Count = 120, Wind = -0.5, Color = Color3.fromRGB(190, 220, 255) })
Window:SetSnow(false)
```

Картинка по умолчанию загружается через `rbxthumb://type=Asset&id=8119252523&w=150&h=150`.
Если знаете ID самой текстуры (Image, а не Decal), можно указать `Image = "rbxassetid://ID"`.
При слабом железе уменьшите `Count`.
