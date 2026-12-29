# Obsidian Glass (ObsidianUI) - Beta

[English](README.md) | **Español**

Librería de interfaz para Roblox en estilo **dark glass minimalista**: categorías arriba, animaciones fluidas, pantalla de carga, sistema de key opcional y diseño pensado para ejecutores en celular y PC.

## Carga rápida (`loadstring`)

Copia y pega este snippet en tu script o ejecutor (Delta, Fluxus, etc.) para cargar la librería de forma remota sin depender de archivos locales en `workspace`:

```lua
local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/NewCreater87/ObsidianGlass/main/ObsidianUI.lua"))()

local Window = UI:CreateWindow({
	Title = "Mi Script",
	Subtitle = "v1.0",
	Theme = "Hielo",
	Loading = {
		Style = "Obsidiana",
		Title = "Mi Script",
		Subtitle = "Iniciando...",
		Duration = 1.5,
	},
})

local Tab = Window:Tab({ Title = "Inicio", Icon = "zap", Badge = "v1" })
Tab:Toggle({ Title = "Activar función", Value = true, Callback = function(v) print(v) end })
```

> **Tip:** Si prefieres un respaldo local cuando pruebas sin internet, puedes envolver `game:HttpGet` en un `pcall` y caer en `readfile("ObsidianUI.lua")`.

## Ventana: `UI:CreateWindow(opciones)`

| Opción | Qué hace | Por defecto |
|---|---|---|
| `Title` | Nombre de la ventana | `"ObsidianUI"` |
| `Subtitle` | Texto bajo el nombre | `"liquid glass"` |
| `Logo` | ID de tu imagen | Inicial del título |
| `Theme` | Nombre del tema | `"Obsidiana"` |
| `Size` | `Vector2` en modo ventana | `600 x 400` |
| `ToggleKey` | Tecla para ocultar o mostrar | `RightControl` |
| `Loading` | `false` o tabla de pantalla de carga | Activada |
| `KeySystem` | Tabla del sistema de key (omitir si es libre) | Desactivado |

## Categorías: `Window:Tab(opciones)`

```lua
local Tab = Window:Tab({ Title = "Jugador", Icon = "user", Badge = "NUEVO" })
```

`Icon` acepta un nombre incluido o el ID de una imagen. `Badge` es opcional.

Iconos incluidos: `house`, `settings`, `palette`, `bell`, `user`, `zap`, `x`, `minus`, `check`, `chevron-down`, `sparkles`, `search`, `info`, `triangle-alert`, `circle-check`, `circle-x`.

## Elementos

La mayoría acepta `Title`, `Desc`, `Callback` y `Flag` (nombre para guardar su valor). `Desc` se ve mejor en botones, interruptores y menús.

### Texto y perfil

```lua
Tab:Section("General")                                   -- separador
Tab:Paragraph({ Title = "Aviso", Content = "Texto" })    -- párrafo
Tab:Profile()                                            -- avatar y nombre del jugador
```

### `Button`: ejecuta una acción

```lua
Tab:Button({ Title = "Ejecutar", Icon = "zap", Callback = function() end })
```

### `AsyncButton`: botón con animación de carga

Gira mientras la función trabaja y avisa si terminó o falló.

```lua
Tab:AsyncButton({ Title = "Calcular jugada", Callback = function() task.wait(2) end })
```

### `Toggle`: interruptor

```lua
local t = Tab:Toggle({ Title = "Modo rápido", Value = false, Flag = "rapido", Callback = function(v) end })
```

### `Slider`: barra deslizante

```lua
Tab:Slider({ Title = "Velocidad", Min = 0, Max = 100, Step = 5, Value = 50, Suffix = "%", Callback = function(v) end })
```

### `Stepper`: botones de menos y más

```lua
Tab:Stepper({ Title = "Profundidad", Min = 6, Max = 16, Step = 1, Value = 12, Callback = function(v) end })
```

### `Dropdown`: menú desplegable

```lua
Tab:Dropdown({ Title = "Modo", Values = { "Normal", "Seguro" }, Value = "Normal", Callback = function(v) end })
Tab:Dropdown({ Title = "Extras", Multi = true, Values = { "Aura", "Estela" }, Callback = function(lista) end })
```

### `Segmented`: selector de opciones en fila

```lua
Tab:Segmented({ Title = "Color", Values = { "Blancas", "Negras" }, Value = "Blancas", Callback = function(v) end })
```

### `Input`: cuadro de texto

```lua
Tab:Input({ Title = "Apodo", Placeholder = "Escribe...", Callback = function(texto) end })
```

### `Keybind`: tecla configurable

El `Callback` se ejecuta al pulsar la tecla elegida.

```lua
Tab:Keybind({ Title = "Atajo", Value = Enum.KeyCode.Q, Callback = function(tecla) end })
```

### `Colorpicker`: selector de color con código HEX

```lua
Tab:Colorpicker({ Title = "Color de flecha", Value = Color3.fromRGB(90, 220, 255), Callback = function(color) end })
```

### `Progress`: barra de progreso (0 a 100)

```lua
local barra = Tab:Progress({ Title = "Progreso", Value = 20 })
barra:Set(80)
```

### `Graph`: gráfica en vivo

```lua
local grafica = Tab:Graph({ Title = "FPS", Max = 60 })
grafica:Push(Window.FPS or 0)
```

### `Discord`: tarjeta de comunidad

Solo aparece si `Link` no está vacío.

```lua
Tab:Discord({ Name = "Mi servidor", Link = "", Logo = nil })
```

> **Nota:** En Roblox no se permite copiar texto automáticamente; el botón solo selecciona el link.

### Leer y cambiar valores

`Toggle`, `Slider`, `Stepper`, `Dropdown`, `Segmented`, `Input`, `Keybind`, `Colorpicker` y `Progress` devuelven un objeto:

```lua
t:Get()           -- lee el valor
t:Set(true)       -- lo cambia y ejecuta el Callback
t:Set(true, true) -- lo cambia sin ejecutar el Callback
Window.Flags["rapido"]:Get()
```

## Funciones de la ventana

| Función | Qué hace |
|---|---|
| `Window:Notify({ Title, Content, Type, Icon, Duration })` | Notificación. `Type`: `info`, `ok`, `aviso`, `error` |
| `Window:Dialog({ Title, Content, Confirm, Cancel, OnConfirm, OnCancel })` | Ventana de confirmación |
| `Window:SetOpen(true / false)` | Abre o minimiza en cápsula |
| `Window:Palette()` | Buscador de funciones (también `LeftControl + K`) |
| `Window:QuickAction({ Title, Icon, Callback })` | Añade un botón al menú rápido |
| `Window:Confetti()` | Lanza confeti |
| `Window:ShowHUD(true / false)` | Muestra FPS, ping y hora |
| `Window:Destroy()` | Elimina la interfaz |

El menú rápido aparece junto a la cápsula al minimizar. La cápsula se mueve manteniendo la rayita y se vuelve medio transparente cuando está quieta.

## Personalización

```lua
Window:SettingsTab()                  -- categoría "Estilo" ya hecha
Window:SetTheme("Amatista")
Window:SetColor("Accent", Color3.fromRGB(255, 255, 255))
Window:SetLook("Minimal")
Window:Set("Radius", 24)
```

**Temas:** `Obsidiana`, `Hielo`, `Amatista`, `Esmeralda`, `Carmesi`, `Oro`, `Oceano`, `Sakura`, `Lava`, `Mono`.

**Colores para `SetColor`:** `Accent`, `Accent2`, `Bg`, `Card`, `Text`, `Sub`.

**Estilos para `SetLook`:** `Cristal negro`, `Neón`, `Minimal`, `Cósmico`.

| Clave de `Set` | Valores |
|---|---|
| `Background` | `Resplandor`, `Particulas`, `Lluvia`, `Ninguno` |
| `Border` | `Flujo`, `Pulso`, `Arcoiris`, `Fijo` |
| `BorderWidth` | 0 a 5 |
| `Transparency` | 0 a 0.6 |
| `Radius` | 8 a 40 |
| `Speed` | 0.4 a 2.5 |
| `Scale` | 0.6 a 1.3 |
| `Font` | `Ubuntu`, `Gotham`, `BuilderSans`, `Nunito`, `Arcade`, `SciFi` |
| `NotifyPosition` | `Abajo derecha`, `Abajo izquierda`, `Abajo centro`, `Arriba derecha`, `Arriba izquierda`, `Arriba centro` |
| `Fullscreen`, `Blur`, `Glow`, `HUD`, `Sounds`, `LoadingScreen` | `true` / `false` |

Iconos y sonido propios:

```lua
UI:AddIcon("espada", 1234567890)
Window.ClickSound = "rbxassetid://1234567890"
```

## Guardar configuración

```lua
local texto = Window:ExportConfig()  -- devuelve un JSON
Window:ImportConfig(texto)
```

## Pantalla de carga

```lua
UI:CreateWindow({
    Loading = { Style = "Anillo", Duration = 3, Steps = { "Cargando...", "Casi listo..." } },
})
```

Opciones: `Title`, `Subtitle`, `Logo`, `Theme`, `Style` (`Obsidiana`, `Anillo`, `Puntos`, `Barras`), `Duration`, `Steps`, `Manual`, `Timeout` (máximo 30 s por defecto), `Custom`, `OnFinish`.

### Controlada a mano

```lua
local carga = UI:Loading({ Manual = true })
carga:SetStatus("Cargando script...")
carga:SetProgress(0.5)  -- de 0 a 1
carga:Finish()
carga:Wait()
```

### Tu propia animación

```lua
UI:Loading({
    Custom = function(zona, tema)
        -- crea tus objetos dentro de "zona"
        return function(tiempo, progreso) end
    end,
})
```

## Sistema de key (opcional)

Si quieres proteger tu script con una key, pasa la tabla `KeySystem` en `CreateWindow`. Lo ideal es validar la key mediante un endpoint externo o API propia (no hardcodeada en el script público):

```lua
UI:CreateWindow({
    KeySystem = {
        Title = "Mi Script",
        Subtitle = "Introduce tu key",
        Verify = function(key)
            -- devuelve true o false
            return key == "MI_KEY"
        end,
        Link = "",
    },
})
```

## Estado

Versión beta. Si encuentras un error, abre un *Issue* con el mensaje de consola y una captura.

## Novedades (nueva actualización):

• Degradados de 3 colores
• Fondo con degradado y ángulo ajustable
• Control global del ángulo de los degradados (0–360°)
• Temas nuevos: Venom, Cyberpunk, Toxic, Aurora y Sangre
• Sliders de transparencia para tarjetas y bordes de cristal
• Nivel de desenfoque ajustable
• Copiar, importar y restablecer tu configuración de estilo
