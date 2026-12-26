# Open World Online

Android-only, simple-graphics 3D multiplayer open-world prototype.

## Project structure
- `game/`: Godot 4 Android game client.
- `server/`: Node.js + WebSocket multiplayer server.
- `render.yaml`: Render Blueprint deployment configuration.

## Deploy the multiplayer server
1. Sign in to Render and choose **New > Blueprint**.
2. Connect this GitHub repository and select the `main` branch.
3. Render reads `render.yaml` and creates the web service.
4. Copy the deployed service URL, then change `server_url` in `game/world.gd` to `wss://YOUR-SERVICE.onrender.com/ws`.

The game client runs on Android; Render hosts only the multiplayer server. The first prototype syncs player positions and is not yet a complete production game.

## Open the game
Install Godot 4, open `game/project.godot`, configure the input actions described in `game/README.md`, then export an Android APK.
