# Godot Android Client

Open this folder as a project in Godot 4. Use the Android export preset after installing Godot's Android build template and configuring the Android SDK.

## First setup
1. Open `project.godot` in Godot 4.
2. In Project > Project Settings > Input Map, add:
   - `move_forward`: W / Up
   - `move_back`: S / Down
   - `move_left`: A / Left
   - `move_right`: D / Right
   - `jump`: Space
3. Export to Android after configuring the Android SDK.
4. After deploying the server, replace `server_url` in `world.gd` with your Render WebSocket URL.

This is an early prototype; touch controls, interpolation, authentication, and production-grade networking are not implemented yet.
