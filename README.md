# jarsu

> **Note**  
> Fork of the original osu! game client customized for compatibility with **[lazer.jar](https://github.com/OpenBancho/lazer.jar)** and the OpenBancho ecosystem.

> [!IMPORTANT]
> **Legal Disclaimer:**  
> Not affiliated with osu! or ppy Pty Ltd.  
> "osu!" is a registered trademark of ppy Pty Ltd.  
> The original codebase is licensed under the MIT License (see [LICENCE](LICENCE)).

---

## Overview

**jarsu** is a desktop-focused fork of the osu! (lazer) client with built-in support for custom backend servers (`lazer.jar` / `bancho.jar`).

### Key Features

- **Custom Server Endpoint Support**: Easily configure and connect to private backend servers via in-game settings.
- **Classic Mod Compatibility**: Seamless interplay with legacy scores and score submissions.
- **Desktop Optimization**: Cleaned and optimized for Windows Desktop environments.

---

## Developing & Building

### Prerequisites

- [.NET 8 / 9+ SDK](https://dotnet.microsoft.com/download)
- Visual Studio 2022+, JetBrains Rider, or VS Code with C# Dev Kit.

### Build and Run

Run directly from the command line:

```shell
dotnet run --project osu.Desktop
```

Or open `osu.Desktop.slnf` / `osu.sln` in your IDE and build/run the `osu.Desktop` project.

### Release

Every release has two Windows downloads:

| File | For servers with |
| --- | --- |
| `win-x64-jarsu.zip` | `CLIENT_MODE=nonstrict`: no anti-cheat, no administrator rights |
| `win-x64-jarsu-anticheat.zip` | `CLIENT_MODE=strict`: includes the OpenWatcher anti-cheat |

GitHub builds and publishes both: **Actions > Release > Run workflow**. No Windows computer is needed.

On your own computer `release.ps1` builds both into `publish\`; the comment at its top lists what the anti-cheat build needs. Upload **both files to the same GitHub release** and keep their names: the "How to connect" page of koneko-web asks its lazer.jar for the mode and links to that file in the latest release.

---

## Licence

The code is licensed under the [MIT licence](LICENCE).  
Copyright (c) 2025 ppy Pty Ltd.
