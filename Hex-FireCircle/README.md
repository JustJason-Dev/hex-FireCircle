# Hex-FireCircle
Standalone FiveM resource. Requires OneSync for server-side player coordinates and routing buckets.
Install the Hex-FireCircle folder in resources and add `ensure Hex-FireCircle` to server.cfg.
Commands: /fcircle, /fcircle2, /fcircle3, /fcircle4, /fcircle5.
Edit config.lua for duration, radius, flame scale, spacing and performance limits.
Uses local looped visual particles on each receiving client, not actual script fires.
Two independent circles per player by default; a third cast is rejected until a slot frees up. Five-second shared cooldown starts only on successful casts. Both limits are configurable.
Ground height falls back to the player's approximate foot height if terrain is unavailable.
Routing bucket changes are reconciled on active clients every two seconds; clients entering a bucket with an existing circle may not see it until a new cast or resource sync.
Verify particle appearance and ground alignment on your individual servers, especially interiors and custom maps.
