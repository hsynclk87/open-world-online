const express = require("express");
const http = require("http");
const { WebSocketServer, WebSocket } = require("ws");
const crypto = require("crypto");
const path = require("path");

const app = express();
app.use(express.static(path.join(__dirname, "public")));
app.get("/api", (_req, res) => res.json({ name: "Open World Online", status: "ok" }));
app.get("/health", (_req, res) => res.json({ status: "healthy", players: players.size }));

const server = http.createServer(app);
const wss = new WebSocketServer({ server, path: "/ws", maxPayload: 1024 });
const players = new Map();

function send(socket, data) {
  if (socket.readyState === WebSocket.OPEN) socket.send(JSON.stringify(data));
}
function broadcast(data, except) {
  const message = JSON.stringify(data);
  for (const socket of wss.clients) {
    if (socket !== except && socket.readyState === WebSocket.OPEN) socket.send(message);
  }
}

wss.on("connection", (socket) => {
  const id = crypto.randomUUID();
  const player = { id, name: "Gezgin", x: 0, y: 0, z: 0 };
  players.set(id, player);
  send(socket, { type: "welcome", id, players: [...players.values()] });
  broadcast({ type: "player_joined", player }, socket);

  let lastUpdate = 0;
  socket.on("message", (raw) => {
    let message;
    try { message = JSON.parse(raw.toString()); } catch { return; }
    if (message.type === "move") {
      const now = Date.now();
      if (now - lastUpdate < 40) return;
      lastUpdate = now;
      const values = [message.x, message.y, message.z];
      if (!values.every((v) => typeof v === "number" && Number.isFinite(v) && Math.abs(v) < 100000)) return;
      player.x = message.x;
      player.y = message.y;
      player.z = message.z;
      broadcast({ type: "player_moved", player }, socket);
    } else if (message.type === "set_name" && typeof message.name === "string") {
      player.name = message.name.trim().slice(0, 20) || "Gezgin";
      broadcast({ type: "player_moved", player }, socket);
    }
  });

  socket.on("close", () => {
    players.delete(id);
    broadcast({ type: "player_left", id });
  });
});

const port = Number(process.env.PORT) || 3000;
server.listen(port, "0.0.0.0", () => console.log(`Game server listening on ${port}`));
