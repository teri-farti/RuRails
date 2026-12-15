# RuRails

![Luau](https://img.shields.io/badge/Luau-00A2FF?logo=roblox&logoColor=white)
![Roblox Studio](https://img.shields.io/badge/Roblox%20Studio-000000?logo=robloxstudio&logoColor=white)
![Rojo](https://img.shields.io/badge/Rojo-7.7.0-E13835)

**RuRails** is a multiplayer Roblox train adventure built with **Luau**, developed by **teri-farti — tf_game**. A dedicated lobby brings players together before their journey through a generated railway world.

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
├── Lobby/
│   ├── default.project.json    # Script-only Rojo sync, port 34875
│   ├── build.project.json      # Full model build profile
│   ├── client/                 # Queue button input and hover effects
│   ├── src/                    # Service scripts, queue system and exported models
│   ├── shared/                 # Shared queue adapter
│   ├── embedded/manifest.json  # Model/class/index source mapping
│   └── export-manifest.json    # Original export inventory
├── Game/
│   ├── default.project.json    # Script-only Rojo sync, port 34874
│   ├── studio.project.json     # Alternative Studio synchronization profile
│   ├── build.project.json      # Full model build profile
│   ├── src/                    # Gameplay systems, client modules and exported models
│   ├── shared/                 # Canonical legacy sources and model adapters
│   ├── embedded/manifest.json  # Model/class/index source mapping
│   └── export-manifest.json    # Original export inventory
├── shared/
│   └── Loading.client.luau     # Game loading controller using the original GUI
├── tests/                      # Placement checks and Studio smoke tests
├── tools/
│   ├── Serve.ps1               # Rojo server and embedded source watcher
│   ├── Sync-Embedded.ps1       # Apply canonical sources to exported models
│   └── EmbeddedSources.cs     # Replace Source while preserving model chunks
├── aftman.toml
└── LICENSE
```

| Place | Rojo port | Default synchronization |
| --- | ---: | --- |
| Lobby | 34875 | Scripts and client queue controller |
| Game | 34874 | Gameplay scripts, modules and loading controller |

Default profiles synchronize code only. World geometry, tools and UI instances remain in Studio. The lobby's editable menu templates are `StarterGui.TpGUi` and `StarterGui.exGUi`; the game loading artwork remains in `ReplicatedStorage.GUI.Loading`.

Exported `.rbxm` files preserve model hierarchies, including duplicate child names. Embedded manifests map each script instance to its canonical Luau source in `shared/` or `embedded/`. Export inventories describe the original import (128 lobby scripts and 517 game scripts), rather than the current refactored script count.

---

## Support my projects

If you want to support the development, here are my crypto addresses:

![EVM](https://img.shields.io/badge/EVM%20(ETH%20%7C%20USDT%20%7C%20BNB%20%7C%20MATIC)-627EEA?style=flat&logo=ethereum&logoColor=white)  
`0x7a6D3A943fb0b83aeF9adfA01899a175daecbBBF`

![Solana](https://img.shields.io/badge/Solana%20(SOL)-9945FF?style=flat&logo=solana&logoColor=white)  
`3CAUvQYbE4kKQvaVErHvxBMPCxvvRYsYt4FpvdUZsYTq`

![TON](https://img.shields.io/badge/TON-0098EA?style=flat&logo=ton&logoColor=white)  
`UQDogqc3a9oA5nD5PUSBtkTqkOVMgHwLx5zGIYFQosZ68SBQ`

![TRON](https://img.shields.io/badge/TRON%20(TRC20)-EF0027?style=flat&logo=tron&logoColor=white)  
`TM8YHpAs9HUFF6MAPvukdUxqax233nRBQZ`

![Stellar](https://img.shields.io/badge/Stellar%20(XLM)-000000?style=flat&logo=stellar&logoColor=white)  
`GAQJG6576Q6OR3HPB6JDFN4K7VF4QH5YBLM6MXKZEEWKLNO6LJ72BQAZ`

![Bitcoin](https://img.shields.io/badge/Bitcoin%20(BTC)-F7931A?style=flat&logo=bitcoin&logoColor=white)  
`bc1qvu9vu6s9snfs5n7cytf2hqhkasg9qamwcyumpq`

---

## Developer

**teri-farti — tf_game**

[![Website](https://img.shields.io/badge/Website-000000?style=flat&logo=googlechrome&logoColor=white)](https://teri-farti.github.io/tf_game_page/)
[![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat&logo=github&logoColor=white)](https://github.com/teri-farti)
[![Roblox](https://img.shields.io/badge/Roblox%20Game-00A2FF?style=flat&logo=roblox&logoColor=white)](https://www.roblox.com/games/75300993614946/unnamed)
