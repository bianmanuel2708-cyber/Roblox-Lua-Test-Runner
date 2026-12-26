# Roblox Lua Test Runner

A Windows desktop companion and a safe Roblox Studio test runner.

## Important distinction

The Windows EXE is a desktop companion that displays installation instructions and the bundled, allowlisted Lua source files. It does not execute Lua, inject code into Roblox, or connect to the Roblox client. Actual tests run in the server context of your own Roblox Studio experience.

## Build the Windows installer

Requirements: Windows, Node.js 22, npm.

```bash
npm install
npm run dist
```

The NSIS installer is generated in `dist/`.

GitHub Actions also builds the installer on every push to `main` and on manual dispatch. Download the artifact named `Roblox-Lua-Test-Runner-Windows` from the Actions run.

## Roblox Studio installation

1. Make a development copy of your experience.
2. Create `ServerStorage/AuthorizedTests`.
3. Add `Test_Math` and `Test_PlayerData` ModuleScripts from `roblox/tests`.
4. Put `LuaTestRunner.server.lua` in `ServerScriptService`.
5. Put `LuaTestUI.client.lua` in `StarterPlayer/StarterPlayerScripts`.
6. Replace the example UserId in the server script with your numeric Roblox UserId.
7. Start a Studio test session.

The server script uses an explicit module allowlist and checks the requesting player's UserId. The modules must return a function receiving a context object.

## Safety notes

- No arbitrary Lua text input, loadstring, client injection, or external-game modification.
- Keep test modules separate from production code.
- STOP is cooperative. A test module must call `ctx:CheckCancelled()` at safe points.
- Do not put untrusted modules in the authorized folder.
- The sample player-data test uses only a local table and never touches live player data or DataStores.

## License

MIT