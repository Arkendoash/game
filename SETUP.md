# Reverend Insanity — Godot 4 Setup Guide

## Project Structure

```
res://
├── project.godot
├── core/
│   ├── GameManager.gd     ← Autoload singleton; owns GameState enum
│   ├── SceneManager.gd    ← Autoload singleton; handles scene transitions + fade
│   └── SaveManager.gd     ← Autoload singleton; JSON save files (user://saves/)
├── ui/
│   ├── theme/
│   │   ├── Theme.gd        ← GDScript design token constants (colours, sizes)
│   │   └── GameTheme.tres  ← Godot Theme resource (button/label defaults)
│   └── screens/
│       └── main_menu/
│           ├── MainMenu.tscn   ← Scene: full layout
│           └── MainMenu.gd     ← Controller: wires buttons, runs animations
└── assets/
    └── fonts/              ← Drop .ttf files here (see step 4)
```

---

## Step-by-Step Setup

### 1 — Create a new Godot 4 project
- Open Godot 4 → **New Project**
- Name: `ReverendInsanity`
- Renderer: **Compatibility** (works on all platforms)

### 2 — Copy the generated files
Copy **all files** from this folder into your project root (where `project.godot` lives).  
Overwrite the default `project.godot`.

### 3 — Register the Autoloads
In Godot: **Project → Project Settings → Autoload**

| Name           | Path                       |
|----------------|----------------------------|
| `GameManager`  | `res://core/GameManager.gd`  |
| `SceneManager` | `res://core/SceneManager.gd` |
| `SaveManager`  | `res://core/SaveManager.gd`  |

> **Order matters** — GameManager must be above SceneManager (it's referenced in SCENE_MAP).

### 4 — (Optional) Add custom fonts
1. Download free fonts — recommended:
   - **Cinzel** (titles) — fonts.google.com/specimen/Cinzel
   - **IM Fell English** (body) — fonts.google.com/specimen/IM+Fell+English
2. Drop `.ttf` files into `res://assets/fonts/`
3. Import them in Godot (auto-detected)
4. In `MainMenu.tscn`, select any Label node → Inspector → **Theme Overrides → Fonts** → assign the font

### 5 — Set the main scene
**Project → Project Settings → Application → Run → Main Scene**  
Set to: `res://ui/screens/main_menu/MainMenu.tscn`

*(Already set in the provided `project.godot`.)*

### 6 — Press F5 (Run)
You should see:
- **Left half**: Chinese title `逆天行道`, English subtitle, Fang Yuan quote
- **Right half**: 4 buttons sliding in with a fade animation
- **Load Game** button is greyed out (no saves yet — will enable when CharCreate screen is built)
- **Quit** exits the app

---

## Adding the Next Screen

When you're ready (e.g. Character Creation):

1. Create folder `res://ui/screens/char_create/`
2. Create `CharCreate.tscn` + `CharCreate.gd` (extending `Control`)
3. Register the scene in `SceneManager.gd`'s `SCENE_MAP`:
   ```gdscript
   GameManager.GameState.CHAR_CREATE: "res://ui/screens/char_create/CharCreate.tscn",
   ```
4. The **New Game** button already calls `GameManager.go_new_game()` → `SceneManager` handles the rest

---

## Architecture at a Glance

```
Button pressed
    ↓
GameManager.go_new_game()
    ↓
GameManager.transition_to(CHAR_CREATE)
    ↓  emits state_changed signal
SceneManager.load_state(CHAR_CREATE)
    ↓  fade out → change_scene_to_file → fade in
CharCreate.tscn loads, CharCreate.gd._ready() runs
```
