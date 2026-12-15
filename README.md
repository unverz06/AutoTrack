# AutoTrack

Add-on for hunters on **World of Warcraft: Forever**. It switches your tracking to match the creature type of your target, so the **Improved Tracking** talent bonus (up to +5 % damage) is always active.

## How it works

- Target a hostile or neutral creature: the matching tracking is activated (Beasts, Demons, Dragonkin, Elementals, Giants, Humanoids, Undead).
- Friendly targets, dead targets and creature types without a tracking (Mechanical, Critter, Totem...) are ignored: your current tracking stays.
- Works in open world, dungeons, raids and battlegrounds, in combat or not.
- A gathering tracking (Find Minerals, Find Herbs...) is left alone outside combat. During a combat it is replaced, and the tracking you had before the combat comes back when it ends. If you change your tracking yourself during the combat, nothing is restored.

## Commands

| Command | Effect |
|---|---|
| `/at on` | Enable the addon |
| `/at off` | Disable the addon |
| `/at test` | Self-test: simulates every creature type and switches the tracking for real, then restores yours (not in combat) |

## Options

Esc > Options > AddOns > AutoTrack:

- Pause the addon while Shift, Ctrl or Alt is held.
- Print one chat line each time the tracking changes (off by default).

## Installation

Copy the addon folder as `Interface/AddOns/AutoTrack` in your `_forever_` directory. During development, `./sync.sh` (or `./sync.sh --watch`) copies it from WSL.

## Development

The project uses spec-driven development with [Spec Kit](https://github.com/github/spec-kit): see `specs/001-auto-hunter-tracking/` (spec, plan, tasks, quickstart) and `.specify/memory/constitution.md`.
