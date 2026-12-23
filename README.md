# Wriggle

A small 2D game engine for C#, built on [raylib-cs](https://github.com/raylib-cs/raylib-cs) and Dear ImGui. You get scenes, input bindings, a debug overlay, and optional modules for effects, physics and sound.

## Install

**Mac or Linux**, paste into a terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/Ibi-bit/Wriggle/master/install.sh | bash
```

**Windows**, paste into PowerShell:

```powershell
irm https://raw.githubusercontent.com/Ibi-bit/Wriggle/master/install.ps1 | iex
```

It asks you:

- what your project is called
- which folder to put it in
- the window title and size
- which optional modules you want
- whether to run the game straight away

Then it creates the project, downloads the modules, builds it and (if you said yes) opens it. You need `git`; if you don't have the .NET SDK it offers to install it for you.

## Make something

Open `Scenes/GameScene.cs`. It's a working scene with a square you can move. Guides for everything are on the **[wiki](https://github.com/Ibi-bit/Wriggle/wiki)**. The short version of what goes where:

| I want to... | It goes in |
|---|---|
| Remember something between frames (health, score, position) | a variable at the top of the scene |
| Load an image or sound, set starting values, pick keys | `OnEnter` |
| Move things, read input, check collisions | `Update` |
| Put something on the screen | `Draw` |
| Add a slider or button for tweaking while I test | `DrawDebugUI` |
| Unload what I loaded | `OnExit` |

Run your game with `dotnet run`.

### Adding another scene

Subclass `Scene` and register it in `Core/Game.cs`:

```csharp
_scenes.Register<PauseScene>(static () => new PauseScene());
```

Then switch to it from any scene with `Scenes.ChangeTo<PauseScene>()`.

## Examples

Small finished games you can clone, run and pick apart.

| [Pong](https://github.com/Ibi-bit/Wriggle.Example.Pong) | [Platformer](https://github.com/Ibi-bit/Wriggle.Example.Platformer) | [Destruction](https://github.com/Ibi-bit/Wriggle.Example.Destruction) |
|---|---|---|
| ![Pong](https://raw.githubusercontent.com/Ibi-bit/Wriggle.Example.Pong/master/screenshot.png) | ![Platformer](https://raw.githubusercontent.com/Ibi-bit/Wriggle.Example.Platformer/master/screenshot.png) | ![Destruction](https://raw.githubusercontent.com/Ibi-bit/Wriggle.Example.Destruction/master/screenshot.png) |
| Scenes and input | Camera and collisions | Physics, effects and sound |

### Watch with sound

Click a picture to open its video.

| Sound propagation | Footsteps | Destructible walls |
|---|---|---|
| [![Sound propagation video](https://raw.githubusercontent.com/Ibi-bit/Wriggle.Sound/master/media/sound.png)](https://github.com/Ibi-bit/Wriggle.Sound/blob/master/media/sound.mp4) | [![Footsteps video](https://raw.githubusercontent.com/Ibi-bit/Wriggle.Footsteps/master/media/footsteps.png)](https://github.com/Ibi-bit/Wriggle.Footsteps/blob/master/media/footsteps.mp4) | [![Destructible walls video](https://raw.githubusercontent.com/Ibi-bit/Wriggle.Example.Destruction/master/media/destruction.png)](https://github.com/Ibi-bit/Wriggle.Example.Destruction/blob/master/media/destruction.mp4) |

## Development controls

| Input | Action |
|-------|--------|
| `F1` | Toggle the ImGui demo window |
| `F2` | Toggle the debug window |
| `F10` | Save a screenshot next to the executable |

For automated screenshots, set `GAME_SHOT_PATH` and optionally `GAME_SHOT_FRAME` (defaults to frame 120).

## Project layout

```text
Program.cs            Entry point
Core/                 Game loop and settings
Scenes/               Your game's scenes
UI/DebugUI.cs         ImGui development overlay and shortcuts
Content/              Images, sounds, fonts; copied to the build output
Modules/              Engine modules, as git submodules
```

Window defaults live in `Core/GameConfig.cs`. On first run, `gameconfig.json` is written next to the executable and read from then on.

## Modules

| Module | What it does | Enable in the `.csproj` |
|---|---|---|
| [Wriggle.Core](https://github.com/Ibi-bit/Wriggle.Core) | Scenes and input bindings | always on |
| [Wriggle.VisualEffects](https://github.com/Ibi-bit/Wriggle.VisualEffects) | Sprite sheets, effects, explosions | `UseWriggleVisualEffects` |
| [Wriggle.Physics](https://github.com/Ibi-bit/Wriggle.Physics) | Physics bodies, destructible terrain, area effects | `UseWrigglePhysics` |
| [Wriggle.Sound](https://github.com/Ibi-bit/Wriggle.Sound) | 2D sound propagation: rooms, doorways, walls, stereo (tested on Linux x64) | `UseWriggleSound` |
| [Wriggle.Footsteps](https://github.com/Ibi-bit/Wriggle.Footsteps) | Footstep sounds by floor material; needs Wriggle.Sound | `UseWriggleFootsteps` |

The installer does this for you. To turn one on later, add the submodule and set its property to `true` at the top of the first `<PropertyGroup>`:

```bash
git submodule add https://github.com/Ibi-bit/Wriggle.Physics.git Modules/Wriggle.Physics
```

```xml
<UseWrigglePhysics>true</UseWrigglePhysics>
```

## Working on the engine itself

```bash
git clone --recurse-submodules https://github.com/Ibi-bit/Wriggle.git
cd Wriggle
dotnet run
```

`Raylib-cs` is pinned to 7.0.1 and `rlImgui-cs` to 3.2.0. Keep these versions compatible, because the ImGui backend depends on raylib's native ABI.
