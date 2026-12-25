# OPEN WORLD — Godot 4

A third-person 3D open-world action-game prototype inspired by the exploration and driving of classic city sandbox games such as GTA III. This is an original project with its own procedural city and placeholder gameplay; it does not use GTA assets or branding.

## Engine
- Godot Engine 4.3+
- GDScript
- Procedural 3D environment; no external assets required

## Run
1. Install Godot 4.3 or newer.
2. Clone this repository.
3. Import the folder containing `project.godot`.
4. Press **F5** to run the project.

## Controls
| Input | Action |
|---|---|
| WASD | Move / drive |
| Mouse | Rotate third-person camera |
| Shift | Sprint |
| E | Enter or exit nearby vehicle |
| Space | Jump / handbrake |
| Esc | Release mouse cursor; click to capture |

## Phase 1 — Core prototype
- Third-person player controller and follow camera
- Drivable placeholder cars
- Basic destination mission and HUD
- Runtime-generated meshes and collision

## Phase 2 — Advanced city environment
- Five named city districts: Downtown, Industrial, Old Town, Waterfront and Residential
- Reworked city grid with connected roads, sidewalks and lane markings
- Varied building blocks, facade windows and a central City Hall landmark
- Four park spaces with trees and paths
- Streetlight props along the road network
- Sky, sunlight, ambient lighting and distance fog
- Live district indicator and minimap with player and mission marker

## Phase 3 — Living city (initial implementation)
- Autonomous traffic cars follow routes along the city road grid
- A timed traffic signal cycles horizontal and vertical right-of-way
- Traffic vehicles slow and stop for red signals and maintain basic spacing behind other traffic
- Pedestrian NPCs walk looping routes along selected sidewalks
- Traffic vehicles are separate from player-drivable cars, so the vehicle-entry interaction remains reserved for parked cars

## Phase 3 — Procedural visual upgrade (initial implementation)
- Forward+ rendering path enabled for advanced real-time lighting and post-processing
- Screen-space ambient occlusion and screen-space indirect lighting
- Volumetric distance fog, glow/bloom and color grading
- Four-split directional sun shadows with soft angular shadowing
- Procedural waterfront with animated wave displacement and screen-space refraction
- Procedural foliage shader with animated wind movement
- Procedurally generated tree branches and weathered PBR building surfaces
- Procedural noise-based surface variation and water refraction

## Visual roadmap
- Next: richer fractal branching, leaf translucency, water ripples/foam and improved vegetation density
- Later: planar/dynamic reflections, volumetric smoke, god rays, heat haze and particle effects
- Advanced production targets: SDFGI/global illumination tuning, depth of field, parallax occlusion mapping, caustics, photoscanned assets and custom clearcoat/flake materials
- Engine limitations: PCSS, per-object motion blur and physically accurate caustics require custom rendering solutions or external assets; they are not enabled by this prototype

## Roadmap
4. Improved traffic behavior, pedestrian variety and vehicle physics
5. Combat, wanted system, police and mission framework
6. Interiors, save/load, audio and expanded world activities
7. Original character, vehicle and environment assets; optimization and release builds

This remains a procedural prototype, not a finished commercial-scale open-world game. The city uses generated placeholder geometry; replace it with original or properly licensed assets as production advances.
