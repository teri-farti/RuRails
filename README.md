# RuRails

![Luau](https://img.shields.io/badge/Luau-00A2FF?logo=roblox&logoColor=white)
![Roblox Studio](https://img.shields.io/badge/Roblox%20Studio-000000?logo=robloxstudio&logoColor=white)
![Rojo](https://img.shields.io/badge/Rojo-7.7.0-E13835)
![Status](https://img.shields.io/badge/Status-Alpha-orange)
![License](https://img.shields.io/badge/License-All%20Rights%20Reserved-red)

**RuRails / Рельсы [Alpha]** is a multiplayer Roblox train adventure built with **Luau**, developed by **teri-farti — tf_game**. A dedicated lobby brings players together before their journey through a generated railway world.

The repository contains the code exported from both Roblox Studio places on **15 December 2026**, with a separate Rojo project for each place. The gameplay implementation now uses shared services and CollectionService tags for item physics, enemy lifecycle, lighting, train controls and input.

---

## Gameplay & Systems

- **Lobby:** party boarding areas with up to four players, countdowns and teleportation to the game place; equipment purchases and persistent currency.
- **Railway journey:** a train, generated terrain, roads, towns, houses, banks, gas stations, utility structures and an end section.
- **Equipment:** firearms, ammunition, melee weapons, explosives, healing and speed drinks, fuel canisters, batteries, flashlights and building materials.
- **World simulation:** day/night progression, ambient sound and NPC spawning.
- **Player systems:** cash, saved equipment, death handling, dropped tools, tutorials, loading interfaces and movement effects.

These features describe the exported implementation; they are not a claim that every system has passed a gameplay test.

---

## Project Structure

```text
RuRails/
├── Lobby/                      # Рельсы [Alpha] — 128 scripts
│   ├── default.project.json    # Rojo, port 34875
│   ├── src/                    # Services, native Luau files and Roblox models
│   ├── shared/                 # Canonical model script sources and adapters
│   ├── embedded/               # Model-to-source manifest
│   │   └── manifest.json       # Exact model/class/index source mapping
│   └── export-manifest.json
├── Game/                       # RuRails Game — 517 scripts
│   ├── default.project.json    # Rojo, port 34874
│   ├── src/
│   ├── shared/                 # Canonical model script sources and adapters
│   ├── embedded/
│   └── export-manifest.json
├── tools/
│   ├── Serve.ps1               # Rojo + embedded source watcher
│   ├── Sync-Embedded.ps1       # Apply embedded Luau edits before a build
│   └── EmbeddedSources.cs      # Preserve model chunks while replacing Source
├── aftman.toml
└── LICENSE
```

| Place | Script | LocalScript | ModuleScript | Total |
| --- | ---: | ---: | ---: | ---: |
| Lobby | 111 | 10 | 7 | 128 |
| Game | 454 | 45 | 18 | 517 |
| **Total** | **565** | **55** | **25** | **645** |

Models are retained because scripts reference their parents, UI controls, tools and world objects. Models can also contain several children with exactly the same name. The `.rbxm` files preserve that hierarchy; `embedded/*.luau` makes every embedded script available as text.

---

## Getting Started

### Requirements

- Roblox Studio and its Rojo plugin (the export session used plugin 7.7.1).
- Rojo CLI **7.7.0**, pinned in `aftman.toml`; install using [Rojo's setup guide](https://rojo.space/docs/v7/getting-started/installation/).
- **PowerShell 7** (`pwsh`) on Windows; the helper compiles its bundled C# source with `Add-Type`.

### Live Synchronization

Open the corresponding existing place in Studio. In a terminal at the repository root, run:

```powershell
# Lobby: localhost:34875
pwsh -NoProfile -File ./tools/Serve.ps1 -Place Lobby
```

For the main game, use a second terminal:

```powershell
# Main game: localhost:34874
pwsh -NoProfile -File ./tools/Serve.ps1 -Place Game
```

In each Studio window, open the Rojo plugin, enter its port and click **Connect**. Stop the helper with **Ctrl+C**. Ports are separate from Rock-2's existing server.

Edit `src/**/*.luau` directly. For scripts inside a model, edit the corresponding `shared/Adapters/*.luau` or `shared/Legacy/*.luau`: the helper updates that model's Source properties, then Rojo sends the model change to Studio. `embedded/manifest.json` identifies the owning model and distinguishes scripts with identical names. Preserve these generated mappings and file names.

Run the helper for embedded edits; running `rojo serve` alone only watches the already-generated model files. Sync direction is **files → Studio**. Changes made only in Studio must be exported separately before replacing these models or rebuilding the mappings.

Top-level project services use `$ignoreUnknownInstances` to preserve unmapped Studio objects. Model branches are synchronized as complete snapshots, so save Studio-only changes to those branches before reconnecting.

### Build

```powershell
pwsh -NoProfile -File ./tools/Sync-Embedded.ps1 -Place Lobby
rojo build Lobby/default.project.json -o Lobby.rbxl

pwsh -NoProfile -File ./tools/Sync-Embedded.ps1 -Place Game
rojo build Game/default.project.json -o Game.rbxl
```

These builds contain the mapped code and models. Existing place settings, lighting, sound and cloud resources remain configured in Studio. The original full `.rbxl` backups from this export are kept locally in `.local/` and are excluded from Git.

### Roblox Services

The imported code retains its original teleport destinations, product identifiers and DataStore names (`PlayerGold`, `PlayerWin`, `PlayerTool`, `PlayerArm`). The lobby's game destination is place `73752416352560`. Configure the relevant resources for your own experience before deploying a fork. Cross-place teleports and cloud persistence require validation in the appropriate Roblox environment.

---

## Validation

Rojo builds and Luau compilation pass. The placement suite checks rail clearance and rotated footprints, including 6,000 symmetry, translation and separation assertions. Engine regression tests are supplied in `tests/studio.project.json`; full gameplay validation is still pending.

## Project Status

Alpha. This repository establishes version control and synchronization for the existing Studio implementation. See each place's `export-manifest.json` for its export counts.

## License

**All rights reserved.** Original RuRails code and assets are proprietary; see [LICENSE](LICENSE). Third-party resources retain their original rights and licenses. No open-source license is granted by this repository.

## Developer

**teri-farti — tf_game**

[![GitHub](https://img.shields.io/badge/GitHub-181717?logo=github&logoColor=white)](https://github.com/teri-farti)
[![Website](https://img.shields.io/badge/Website-000000)](https://teri-farti.github.io/tf_game_page/)

Built with Roblox Studio · Luau · Rojo · Git.


## Studio synchronization profile

The default Lobby and Game Rojo projects synchronize scripts only. Geometry, models and UI instances remain in Studio. The original model build profiles are retained as Game/build.project.json and Lobby/build.project.json. After the first script connection, run "require(game.ReplicatedStorage.RuRails.StudioMigration).Apply()" from Studio's Command Bar to replace matching legacy script sources in existing models. Review Studio's output before saving. Engine validation remains pending.
