<div align="center">
<img src="ascii-title-banner.png" alt="SUPER PIXEL RUN">
</div>

<hr>

<div align="center">
<h3>CSE3120 — Contest 2</h3>
<p><strong>Developers:</strong> Michael Woodyard &amp; Kelsey Hahn</p>

![Language](https://img.shields.io/badge/Language-x86_MASM-61D6D6?style=flat-square)
![Library](https://img.shields.io/badge/Library-Irvine32-FFD700?style=flat-square)
![Platform](https://img.shields.io/badge/Platform-Windows_Console-3B78FF?style=flat-square)
![Status](https://img.shields.io/badge/Status-Feature_Complete-2EA44F?style=flat-square)
</div>

<hr>

## Project Overview

Super Pixel Run is a 2D auto-scrolling console platformer developed in 32-bit x86 Assembly (MASM) with the Irvine32 library, inspired by Super Mario Bros. and the Chrome Dinosaur game.

Players jump over ground spikes (`/^\`), hold crouch beneath flying birds (`\v/`), stomp walker enemies (`/o\`) for bonus points and bounce height, and collect variable-height coins (`(¢)`) across procedurally randomized endless stages.

After clearing each stage, players can either cash out on the victory screen or continue pushing into higher stages to beat their session high score.

## Division of Responsibilities

### Kelsey — Backend & Game Logic

- Player movement, jumping physics, and gravity
- Hold-to-crouch input handling (`GetAsyncKeyState`)
- Collision detection (spikes, flying birds, stompable walkers, and coins)
- Procedural obstacle and coin spawning (`RandomRange`)
- Player health, scoring, and stage completion progression
- Game state management and backend testing

### Michael — Frontend & Presentation

- Flicker-free console frame renderer and row clearing
- 3D ASCII title screen, console dimension check (`95x25`), and How-To-Play menu
- Title attract-mode demo animation and 4-row colored hero sprite frames
- Dynamic stage banners, victory/game-over screens, and high-score display
- Color-coded HUD and stage progress bar

### Shared Responsibilities

- Integration of game logic and rendering
- Compilation and build scripts (`build.bat`)
- Gameplay balancing and testing
- Documentation and class demonstration

## File Structure

| File | Purpose |
|---|---|
| `main.asm` | Program entry point, primary game loop, input draining, and stage-clear prompts |
| `game.asm` | Player physics, procedural world scrolling, and hazard/collectible collisions |
| `levels.asm` | Stage initialization, completion checks, endless stage advancement, and game reset |
| `game.inc` | Shared constants, Win32 prototypes, and `EXTERNDEF` state declarations |
| `renderer.asm` | Console rendering, HUD/progress bar, stage banners, and victory/game-over screens |
| `player_animation.asm` | 4-row colored hero sprite rendering (running, jumping, and crouching frames) |
| `title_animation.asm` | Console size check, 3D ASCII banner, title demo animation, and How-To-Play screen |
| `build.bat` | MASM assembly and Win32 console linking script |
| `README.md` | Project documentation |

## Game Architecture

The backend maintains the current game state independently of the renderer.

Each iteration of the game loop:

1. Polls crouch key state and drains buffered keyboard input (`ReadKey`).
2. Updates player vertical position, jump velocity, and gravity (`UpdatePlayer`).
3. Scrolls hazards and coins, spawns randomized obstacles, and resolves collisions (`UpdateWorld`).
4. Checks for game over (`lives == 0`) or stage completion (`levelProgress == LEVEL_GOAL`).
5. Renders the current frame without modifying game state (`RenderFrame`).
6. Waits for a steady frame delay (`45 ms`) before the next iteration.

## Development Roadmap

### Phase 1 — Core Mechanics

- [x] Establish compilation environment (`build.bat`)
- [x] Initialize game state
- [x] Implement player movement
- [x] Implement jumping and gravity
- [x] Implement ground collision
- [x] Establish the main game loop

### Phase 2 — Level Gameplay

- [x] Implement stage layouts and progress bar
- [x] Implement ground spikes, flying birds, and stompable walker enemies
- [x] Implement player health, lives, and stage-clear continue/cash-out flow
- [x] Implement variable-height collectibles and scoring (`+10` spike, `+30` stomp, `+50` coin)
- [x] Implement endless procedural stage progression

### Phase 3 — Visuals & Integration

- [x] Create 3D ASCII title screen and attract-mode demo
- [x] Create flicker-free game renderer
- [x] Integrate backend and frontend modules
- [x] Display color-coded HUD, progress bar, and session high score
- [x] Implement animated running, jumping, and crouching hero sprites
- [x] Test complete gameplay

### Optional Features Implemented

- [x] Moving and stompable enemies (`/o\` walkers and `\v/` birds in Stage 2+)
- [x] Procedurally randomized spawn spacing and coin heights

## Controls

| Input | Action |
|---|---|
| `Space` / `Up Arrow` | Jump |
| `Down Arrow` (Hold) | Crouch beneath flying birds |
| `C` | Continue to next stage on Stage Cleared screen |
| `S` | Stop & claim victory on Stage Cleared screen |
| `R` | Replay after victory or game over |
| `Esc` | Exit game |
| `1` / `2` / `3` | Navigate the main menu |

## Development Guidelines

To comply with the Contest 2 grading requirements:

- Each commit contains no more than 20 changed lines.
- Commit messages clearly describe the changes made.
- Code compiles cleanly before each commit.
- Procedures and non-obvious logic are documented.
- Backend and frontend changes remain modular across separate `.asm` files.

## Compilation & Execution

Requirements:
- Windows
- Microsoft Macro Assembler (32-bit MASM)
- Irvine32 library installed in `C:\Irvine`
- Visual Studio x86 Native Tools Command Prompt

Open the x86 Native Tools Command Prompt and navigate to the repository:
```cmd
build.bat
main.exe
```
The console window must be at least 95 columns wide by 25 rows tall.
