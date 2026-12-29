# Obsidian Glass (ObsidianUI) - Beta

**English** | [Español](README.es.md)

A **minimalist dark glass** UI library for Roblox: top categories, smooth animations, loading screen, optional key system, and layouts built for executors on mobile and PC.

Note: built-in labels and some option values are in Spanish. Type those values exactly as shown.

## Quick load (`loadstring`)

Drop this snippet into your script or executor (Delta, Fluxus, etc.) to load the library remotely without touching local `workspace` files:

```lua
local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/NewCreater87/ObsidianGlass/main/ObsidianUI.lua"))()

local Window = UI:CreateWindow({
	Title = "My Script",
	Subtitle = "v1.0",
	Theme = "Hielo",
	Loading = {
		Style = "Obsidiana",
		Title = "My Script",
		Subtitle = "Starting...",
		Duration = 1.5,
	},
})

local Tab = Window:Tab({ Title = "Home", Icon = "zap", Badge = "v1" })
Tab:Toggle({ Title = "Enable feature", Value = true, Callback = function(v) print(v) end })
```

> **Tip:** If you want an offline fallback during local testing, wrap `game:HttpGet` in a `pcall` and fall back to `readfile("ObsidianUI.lua")`.

## Window: `UI:CreateWindow(options)`

| Option | Description | Default |
|---|---|---|
| `Title` | Window name | `"ObsidianUI"` |
| `Subtitle` | Text under the name | `"liquid glass"` |
| `Logo` | Your image ID | Title's first letter |
| `Theme` | Theme name | `"Obsidiana"` |
| `Size` | `Vector2` in windowed mode | `600 x 400` |
| `ToggleKey` | Show/hide key | `RightControl` |
| `Loading` | `false` or a loading screen table | Enabled |
| `KeySystem` | Key system table (omit if unlocked) | Disabled |

## Tabs: `Window:Tab(options)`

```lua
local Tab = Window:Tab({ Title = "Player", Icon = "user", Badge = "NEW" })
```

`Icon` takes a built-in name or an image ID. `Badge` is optional.

Built-in icons: `house`, `settings`, `palette`, `bell`, `user`, `zap`, `x`, `minus`, `check`, `chevron-down`, `sparkles`, `search`, `info`, `triangle-alert`, `circle-check`, `circle-x`.

## Elements

Most accept `Title`, `Desc`, `Callback` and `Flag` (name used to save the value). `Desc` looks best on buttons, toggles and dropdowns.

```lua
Tab:Section("General")                                      -- divider
Tab:Paragraph({ Title = "Notice", Content = "Text" })       -- paragraph
Tab:Profile()                                               -- player avatar and name

-- Runs an action
Tab:Button({ Title = "Run", Icon = "zap", Callback = function() end })

-- Spins while working, then reports success or failure
Tab:AsyncButton({ Title = "Calculate move", Callback = function() task.wait(2) end })

local t = Tab:Toggle({ Title = "Fast mode", Value = false, Flag = "fast", Callback = function(v) end })

Tab:Slider({ Title = "Speed", Min = 0, Max = 100, Step = 5, Value = 50, Suffix = "%", Callback = function(v) end })

-- Minus and plus buttons
Tab:Stepper({ Title = "Depth", Min = 6, Max = 16, Step = 1, Value = 12, Callback = function(v) end })

Tab:Dropdown({ Title = "Mode", Values = { "Normal", "Safe" }, Value = "Normal", Callback = function(v) end })
Tab:Dropdown({ Title = "Extras", Multi = true, Values = { "Aura", "Trail" }, Callback = function(list) end })

-- Options in a row
Tab:Segmented({ Title = "Color", Values = { "White", "Black" }, Value = "White", Callback = function(v) end })

Tab:Input({ Title = "Nickname", Placeholder = "Type...", Callback = function(text) end })

-- Callback runs when the chosen key is pressed
Tab:Keybind({ Title = "Shortcut", Value = Enum.KeyCode.Q, Callback = function(key) end })

-- Color picker with HEX code
Tab:Colorpicker({ Title = "Arrow color", Value = Color3.fromRGB(90, 220, 255), Callback = function(color) end })

-- Progress bar, 0 to 100
local bar = Tab:Progress({ Title = "Progress", Value = 20 })
bar:Set(80)

-- Live graph
local graph = Tab:Graph({ Title = "FPS", Max = 60 })
graph:Push(Window.FPS or 0)
```

### Discord card

Only appears if `Link` is not empty.

```lua
Tab:Discord({ Name = "My server", Link = "", Logo = nil })
```

> **Note:** Roblox can't copy text automatically: the button only selects the link.

### Reading and changing values

`Toggle`, `Slider`, `Stepper`, `Dropdown`, `Segmented`, `Input`, `Keybind`, `Colorpicker` and `Progress` return an object:

```lua
t:Get()           -- read the value
t:Set(true)       -- change it and run the Callback
t:Set(true, true) -- change it without running the Callback
Window.Flags["fast"]:Get()
```

## Window functions

| Function | Description |
|---|---|
| `Window:Notify({ Title, Content, Type, Icon, Duration })` | Notification. `Type`: `info`, `ok`, `aviso` (warning), `error` |
| `Window:Dialog({ Title, Content, Confirm, Cancel, OnConfirm, OnCancel })` | Confirmation dialog |
| `Window:SetOpen(true / false)` | Open, or minimize to a capsule |
| `Window:Palette()` | Function search (also `LeftControl + K`) |
| `Window:QuickAction({ Title, Icon, Callback })` | Add a button to the quick menu |
| `Window:Confetti()` | Throw confetti |
| `Window:ShowHUD(true / false)` | Show FPS, ping and time |
| `Window:Destroy()` | Remove the UI |

The quick menu sits next to the capsule when minimized. Hold the little bar to move it; it turns semi-transparent when idle.

## Customization

```lua
Window:SettingsTab()                  -- ready-made "Estilo" (Style) tab
Window:SetTheme("Amatista")
Window:SetColor("Accent", Color3.fromRGB(255, 255, 255))
Window:SetLook("Minimal")
Window:Set("Radius", 24)
```

**Themes:** `Obsidiana`, `Hielo`, `Amatista`, `Esmeralda`, `Carmesi`, `Oro`, `Oceano`, `Sakura`, `Lava`, `Mono`.

**Colors for `SetColor`:** `Accent`, `Accent2`, `Bg`, `Card`, `Text`, `Sub`.

**Looks for `SetLook`:** `Cristal negro`, `Neón`, `Minimal`, `Cósmico`.

| `Set` key | Values |
|---|---|
| `Background` | `Resplandor` (glow), `Particulas` (particles), `Lluvia` (rain), `Ninguno` (none) |
| `Border` | `Flujo` (flow), `Pulso`, `Arcoiris`, `Fijo` |
| `BorderWidth` | 0 to 5 |
| `Transparency` | 0 to 0.6 |
| `Radius` | 8 to 40 |
| `Speed` | 0.4 to 2.5 |
| `Scale` | 0.6 to 1.3 |
| `Font` | `Ubuntu`, `Gotham`, `BuilderSans`, `Nunito`, `Arcade`, `SciFi` |
| `NotifyPosition` | `Abajo derecha` (bottom right), `Abajo izquierda` (bottom left), `Abajo centro` (bottom center), `Arriba derecha` (top right), `Arriba izquierda` (top left), `Arriba centro` (top center) |
| `Fullscreen`, `Blur`, `Glow`, `HUD`, `Sounds`, `LoadingScreen` | `true` / `false` |

Custom icons and sound:

```lua
UI:AddIcon("sword", 1234567890)
Window.ClickSound = "rbxassetid://1234567890"
```

## Saving settings

```lua
local json = Window:ExportConfig()
Window:ImportConfig(json)
```

## Loading screen

```lua
UI:CreateWindow({
    Loading = { Style = "Anillo", Duration = 3, Steps = { "Loading...", "Almost ready..." } },
})
```

Options: `Title`, `Subtitle`, `Logo`, `Theme`, `Style` (`Obsidiana`, `Anillo` = ring, `Puntos` = dots, `Barras` = bars), `Duration`, `Steps`, `Manual`, `Timeout` (30 s by default), `Custom`, `OnFinish`.

### Manual control

```lua
local loading = UI:Loading({ Manual = true })
loading:SetStatus("Loading script...")
loading:SetProgress(0.5)  -- 0 to 1
loading:Finish()
loading:Wait()
```

### Your own animation

```lua
UI:Loading({
    Custom = function(stage, theme)
        -- create your objects inside "stage"
        return function(time, progress) end
    end,
})
```

## Key system (optional)

If you want to gate your script behind a key, pass a `KeySystem` table to `CreateWindow`. For production, validate keys against your own backend/API rather than hardcoding them in public scripts:

```lua
UI:CreateWindow({
    KeySystem = {
        Title = "My Script",
        Subtitle = "Enter your key",
        Verify = function(key)
            -- return true or false
            return key == "MY_KEY"
        end,
        Link = "",
    },
})
```

## Status

Beta. If you find a bug, open an *Issue* with the console message and a screenshot.

## Features (new update):

• 3-color gradients
• Gradient background with adjustable angle
• Global gradient angle control (0–360°)
• New themes: Venom, Cyberpunk, Toxic, Aurora and Sangre
• Card and glass border transparency sliders
• Adjustable blur level
• Copy, import and reset your style settings
