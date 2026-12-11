# LANTERN Roblox Connect — API + Studio integration

## API service
- Node 20 / Express
- Meshy v2 text-to-3D task creation and task polling
- Tripo v3 text-to-model task creation and task polling
- OpenAI Responses API structured Roblox map blockout generation
- PostgreSQL-backed per-user daily quotas, 50 per feature, KST calendar reset at 00:00
- Authenticated Studio plugin polling endpoint

## Required Render environment variables
- DATABASE_URL (PostgreSQL connection string)
- MESHY_API_KEY (optional; needed for Meshy 3D and motion)
- TRIPO_API_KEY (optional; needed for Tripo 3D)
- OPENAI_API_KEY (needed for AI map blueprints)
- STUDIO_PLUGIN_TOKEN (long random secret shared only with the installed Studio plugin)
- ALLOWED_ORIGINS (optional; comma-separated site origins)
- OPENAI_MAP_MODEL (optional; defaults to gpt-5-mini)
- TRIPO_MODEL (optional; defaults to v3.5-20261108)

Never put provider keys in browser JavaScript or commit them to Git.

## Current integration limitations
- Meshy Text-to-Motion requires a rigged character/task context; this API starter accepts an optional `options` object but does not yet implement the full upload → rig → motion pipeline. In South Korea, do not select Meshy's `prime` model because its docs say it is unavailable in South Korea.
- Map generation creates a validated primitive-part blockout JSON and the Studio plugin inserts those parts into Workspace. It is not a photorealistic terrain/asset generator.
- 3D provider jobs are submitted and polled, but model-file download, conversion, and Roblox asset upload/import still need a separate secure worker and Roblox Open Cloud credentials.
- Studio plugin currently applies map blockout commands. It does not automatically import external FBX/GLB models or publish experiences.
- User identity header is a prototype identifier; production requires Roblox OAuth/account authentication and server-issued user IDs before public launch.
- Job failures should be refunded in quota accounting before commercial release; the starter keeps the reservation on provider submission failure and requires a production retry/refund handler.

## Install plugin
1. Open Roblox Studio.
2. Create a local plugin script and paste `roblox-plugin/LANTERN_Connect.plugin.lua`.
3. Set API URL to the deployed API URL.
4. Set plugin token to the same secret configured as `STUDIO_PLUGIN_TOKEN` on Render.
5. Allow the plugin to contact the API domain when Studio asks.
6. Use **연결 테스트**, then generate a map in the website and click **AI 맵 명령 가져오기** in the plugin.

Roblox Studio may prompt to allow the plugin's HTTP requests to the API domain. The user can revoke this permission from Plugin Management.
