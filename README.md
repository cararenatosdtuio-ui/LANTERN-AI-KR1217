# LANTERN Roblox Connect

A Korean-first Roblox AI creation workspace prototype.

## Included
- Dark creator dashboard and navigation for 3D, animation, map, Luau and Studio integration
- KST calendar-day quota display (midnight Asia/Seoul rollover) stored locally in the browser
- Prompt enhancement helper and local draft library
- Responsive layout

## Important implementation status
This repository currently contains a front-end prototype. It does **not** call Tripo/Meshy or any other model API, does not authenticate users, does not enforce quotas server-side, and does not connect to Roblox Studio. The generation action intentionally reports that provider integration is not configured instead of pretending to generate assets.

## Production work required
1. Add authenticated accounts and server-side quota accounting (50/day per feature, KST reset at 00:00; failed jobs refunded).
2. Integrate a licensed 3D generation provider (e.g. Tripo or Meshy) using server-only API credentials.
3. Add rigging/animation provider and a Roblox-compatible export pipeline.
4. Implement map generation to Roblox terrain/instances and a signed Studio plugin bridge.
5. Add object storage, background jobs, moderation, abuse controls, and billing/cost limits.

Never put provider API keys in browser JavaScript.
