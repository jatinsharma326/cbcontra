# Neon Runner: City Sprint

A fully playable Rojo-compatible Roblox side-scrolling run-and-gun game inspired by Contra. Fight through four enemy waves across a bright neon city with downtown skyscrapers, park avenues, metro bridges, and rooftop plazas. Reach City Hall before time runs out.

## What Is Included

- 2.5D side-scrolling camera locked to a fixed combat plane.
- Player movement with Roblox humanoids and server-side Z-plane clamping.
- **Bidirectional shooting** — fire left or right depending on movement direction.
- Hold left mouse or `F` to shoot; `W`/`Up` and `S`/Down` aim diagonally.
- Space to jump.
- Server-authoritative projectile damage, fire-rate validation, and anti-spam.
- Five weapons: Rifle, Spread (shotgun), Laser, Grenade Launcher (arc + AoE), Homing Rockets.
- Four distinct city districts + BOSS FIGHT at City Hall: **Warlord Titan** with 3 phases (aimed shots, spread bursts, rocket volleys, drone summons).
- Enemy types: City Thug (runner), Rifle Soldier, Gun Turret, Drone (flyer), Warlord Titan (boss).
- Enemy bullets, contact damage, and environmental pit hazards.
- Power-ups: Med Kit, Spread Gun, Laser Rifle, Grenade Launcher, Homing Rockets, Energy Shield, Rapid Fire.
- Mobile touch controls (move/jump/fire/aim buttons appear automatically).
- Boss health bar, buff readout, damage vignette, shockwave rings.
- Timer, objective, health, lives, score, weapon, and wave HUD.
- Win condition: reach City Hall. Lose conditions: run out of lives or time.
- Bright daylight city with concrete roads, sidewalks, lane markings, glass buildings, city trees, benches, planters, fountains, taxis, bus stops, street lamps, food trucks, billboards, and neon signs.
- Contra-style explosion effects with debris, core flash, and point lights.

## How To Run

1. Install Rojo if you want live sync: `rojo serve default.project.json`.
2. Open Roblox Studio and connect with the Rojo plugin.
3. Press Play.

If you are not using Rojo, create a Roblox place manually and copy the scripts into the matching services shown in `default.project.json`.

## Controls

- `A` / `D` or Arrow Keys: move left / right (also sets aim direction)
- `Space`: jump
- `W` / `S` or Up / Down: aim up / down
- Left Mouse or `F`: fire (shoots in the direction you are facing)

## Project Structure

- `src/ReplicatedStorage/Shared`: Constants, enemy configs, wave configs, weapon configs, power-up configs, zone scene configs.
- `src/ServerScriptService/Server/Services`: Collision, Level, Audio, Effects, Player, PowerUp, Enemy, Projectile, Wave, GameLoop.
- `src/ServerScriptService/Server/Game.server.lua`: server bootstrap.
- `src/StarterPlayer/StarterPlayerScripts/Client/Client.client.lua`: client camera, input, HUD, and effects.

## Enemy Types

| Type | Health | Speed | Behavior |
|------|--------|-------|----------|
| City Thug | 32 | Fast | Rushes directly at the player |
| Rifle Soldier | 52 | Medium | Moves, stops, and shoots |
| Gun Turret | 145 | Slow | Heavy, fires powerful shots |
| Drone | 30 | Fast | Flies and shoots, hard to hit |

## Next Upgrades

- Save high scores with DataStores.
- Add wall-jumping and ledge-grab mechanics.
- More boss variants and endless mode.
