# The Maze: a 3D maze game in 80x86 assembly

A first-person 3D maze game for DOS, written from scratch in 16-bit x86 assembly (TASM, Ideal mode).
There is no game engine or graphics library: the lines, filled walls, perspective view, maze generation and sound are all in a single file, [`maze.asm`](maze.asm).

> **Made before AI coding tools.** I designed and wrote this game myself between November 2020 and May 2021, before GitHub Copilot or ChatGPT were released. No AI was used to write the game.

| | |
|---|---|
| ![Title screen](docs/title.png) | ![Looking down a corridor](docs/corridor.png) |
| ![A coin on the floor](docs/coin.png) | ![2D map view](docs/map.png) |

## The game

The goal is not to find an exit but to collect every coin scattered on the maze floor. The yellow squares at the top of the screen show how many are left. Each game generates a new random maze with random wall colors.

| Key | Action |
|---|---|
| `Enter` | Start the game |
| `C` (title screen) | Change the number of coins (1 to 9) |
| `I` (title screen) | Instructions |
| `↑` / `↓` | Move forward / backward |
| `←` / `→` | Turn left / right |
| `V` (hold) | Peek at the 2D map |
| `G` | Generate a new maze |
| `Esc` | Exit |

## How it works

- **Graphics:** VGA mode 13h (320x200, 256 colors), writing pixels directly to video memory at `A000h`.
- **3D view:** a table of nested rectangles defines the perspective at each depth. `draw_3d` walks forward from the player's cell, drawing walls, side passages and coins, with clipping where a side passage is only partly visible.
- **Maze generation:** `generate` carves a random path until it gets stuck, then `find` picks an unvisited cell next to the existing route and carving continues until the grid is full.
- **Random numbers:** a linear-feedback shift register (LFSR), seeded from the BIOS timer.
- **Sound:** a two-note effect played on the PC speaker when a coin is collected.

## Running it

You need [DOSBox](https://www.dosbox.com/). Mount the `bin` folder and run the game:

```
mount c C:\path\to\this\repo\bin
c:
MAZE
```

If it feels slow, press `Ctrl+F12` to raise DOSBox's CPU speed.

`bin/MAZE.EXE` is the original 2021 build.

## Building it

With Turbo Assembler and Turbo Linker (not included here):

```
tasm /zi maze.asm
tlink /v maze.obj
```

The maze size is set by `wid` (up to 14) and `height` (up to 8) at the top of `maze.asm`. Don't use a 1x1 maze.

## Version history

I wasn't using Git at the time and saved each version as a separate file. Those files were imported here in 2026 as one commit and tag per version. Each commit's author date is the original file's last-modified date, so a few are out of order where I went back to an older file.

| Version | What changed |
|---|---|
| `v1` | Random line-drawing experiment |
| `v2` | Grid-based maze generation |
| `v3` | Generation continues after dead ends |
| `v4` | Configurable maze size |
| `v5` | First 3D view, player movement |
| `v6` | Side passages and more depth in 3D |
| `v7` | First LFSR attempt (unfinished, doesn't assemble) |
| `v8` | Working LFSR, regenerating the maze |
| `v9` | Random wall colors |
| `v10` | Coins and opening screen |
| `v11` | Final version: sound, instructions, ending screen, arrow keys |

To see the changes between two versions: `git diff v10 v11 -- maze.asm`

## Credits

- The LFSR is based on [Wikipedia's article](https://en.wikipedia.org/wiki/Linear-feedback_shift_register).
- An earlier title screen, still in the source, uses a maze from [asciiart.eu](https://www.asciiart.eu/art-and-design/mazes).

The game's code is unchanged from 2021. AI was used only in 2026, to import the old versions into Git, capture the screenshots and draft this README.
