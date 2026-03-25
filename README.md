# WARZONE-IO 🎮

A real-time multiplayer FPS battle royale game built with Three.js, Socket.io, Node.js, Railway, and Supabase.

## Architecture

```
warzone-io/
├── server/          ← Node.js + Socket.io (deploy to Railway)
│   ├── index.js     ← Entry point, socket handling, HTTP routes
│   ├── match.js     ← Authoritative game loop, shooting, kills
│   ├── zone.js      ← Shrinking safe zone logic
│   ├── loot.js      ← Loot spawning
│   └── constants.js ← Shared game constants
│
├── client/          ← Three.js FPS (deploy to Vercel/Netlify/Railway)
│   ├── index.html   ← HUD, screens, styles
│   └── src/
│       ├── main.js      ← Game loop, orchestration
│       ├── world.js     ← Three.js scene, buildings, zone visual
│       ├── player.js    ← FPS controller, movement, camera
│       ├── network.js   ← Socket.io client wrapper
│       ├── hud.js       ← HUD updates
│       ├── minimap.js   ← Canvas minimap
│       └── input.js     ← Keyboard/mouse input
│
└── supabase_schema.sql  ← Run once in Supabase SQL editor
```

## Controls

| Key | Action |
|-----|--------|
| WASD | Move |
| Mouse | Aim |
| Left Click | Shoot |
| Shift | Sprint |
| Space | Jump |
| R | Reload |
| F | Pick up item |

## Quick Start (Local)

### 1. Clone & install

```bash
git clone <your-repo>

# Server
cd server && npm install

# Client
cd ../client && npm install
```

### 2. Configure environment

```bash
# server/.env
cp server/.env.example server/.env
# Fill in SUPABASE_URL and SUPABASE_SERVICE_KEY (or leave blank to skip persistence)

# client/.env
echo "VITE_SERVER_URL=http://localhost:3001" > client/.env
```

### 3. Set up Supabase

1. Create a project at [supabase.com](https://supabase.com)
2. Open the SQL editor and run `supabase_schema.sql`
3. Copy your Project URL and **service_role** key into `server/.env`

### 4. Run

```bash
# Terminal 1 — server
cd server && npm run dev

# Terminal 2 — client
cd client && npm run dev
```

Open two browser tabs at `http://localhost:5173` and you're playing!

---

## Deploy to Railway (Server)

1. Push your repo to GitHub
2. Create a new Railway project → **Deploy from GitHub repo**
3. Select the `/server` folder (or set root directory to `server`)
4. Add environment variables in Railway dashboard:
   - `SUPABASE_URL`
   - `SUPABASE_SERVICE_KEY`
5. Railway auto-detects Node.js and runs `npm start`
6. Copy the generated Railway URL (e.g. `https://warzone-io-production.up.railway.app`)

## Deploy Client (Vercel recommended)

```bash
cd client
# Set your Railway URL:
echo "VITE_SERVER_URL=https://your-app.up.railway.app" > .env

npm run build
# Deploy the dist/ folder to Vercel, Netlify, or Railway Static
```

Or one-click with Vercel:
```bash
npm i -g vercel
vercel --prod
# Answer prompts, set VITE_SERVER_URL env var in Vercel dashboard
```

---

## Game Features

### Server-side (authoritative)
- **20Hz game tick** — position sync, zone damage, kill detection
- **Hitscan shooting** — AABB ray-box intersection per player
- **Safe zone** — 6 stages, shrinks every 30s over 15s, 2HP/tick outside
- **Loot system** — 120 items spawned (weapons, ammo, heals, shields)
- **Match lifecycle** — lobby → countdown → active → ended
- **Auto-matchmaking** — players fill lobbies up to 24, overflow starts new match

### Client-side
- **Three.js FPS** — perspective camera, pointer lock, smooth movement
- **3D world** — terrain, 40 buildings, 200 trees, fog
- **Minimap** — real-time canvas with zone, players, direction
- **Full HUD** — HP/shield bars, weapon info, kill feed, alive count, zone warning
- **Loot pickups** — animated floating items with proximity prompt

### Supabase persistence
- Match history with full results JSON
- Per-player stats: wins, kills, matches played, best game
- Leaderboard view with K/D ratio
- `upsert_player_stats` RPC for atomic stat updates

---

## Customization

### Tweak gameplay
Edit `server/constants.js`:
- `TICK_RATE` — server tick rate (default 20Hz)
- `ZONE.SHRINK_INTERVAL_MS` — time between zone shrinks
- `WEAPONS` — damage, fire rate, range per weapon
- `LOBBY.MIN_PLAYERS` — minimum to start countdown (set to 1 for solo testing)

### Add weapons
1. Add entry to `WEAPONS` in `constants.js`
2. Add to `LOOT_ITEMS` with a weight
3. Update weapon name display in `client/src/hud.js`

### Bigger maps
Change `MAP_SIZE` in `constants.js` (both files use it) — increase building/tree counts in `world.js` accordingly.
