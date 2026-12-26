# Roblox Lua Test Runner

A Roblox in-experience interface for running developer-approved test modules, plus a Windows desktop companion.

## How it works

When a player joins the experience, a floating L button opens the Lua Runner panel. The panel includes a text editor, EJECUTAR, DETENER, and LIMPIAR buttons, and a result area.

The editor accepts up to five approved commands in one submission. Blank lines, Lua-style comments, and an optional trailing semicolon are supported:

    -- Run the math tests
    Runner.Run("Test_Math");
    Runner.Run("Test_PlayerData")

Each command maps to a ModuleScript explicitly approved by the experience developer. The server parses the input and calls only those modules. Submitted text is never passed to loadstring, require(assetId), or a general-purpose Lua interpreter.

**Important Roblox limitation:** a published Roblox experience cannot execute arbitrary Lua source pasted by a player. Executor-only APIs such as loadstring(game:HttpGet(...)) are not supported in a normal experience. This project provides an in-game editor and controlled runner for approved modules, not a general-purpose executor.

## Roblox Studio installation

1. Open your own experience in Roblox Studio.
2. Create ServerStorage/AuthorizedTests.
3. Add Test_Math and Test_PlayerData ModuleScripts from roblox/tests.
4. Put LuaTestRunner.server.lua in ServerScriptService.
5. Put LuaTestUI.client.lua in StarterPlayer/StarterPlayerScripts.
6. In the server script, replace 123456789 with your numeric Roblox UserId.
7. Publish your experience and join it to see the floating L button.

Only UserIds listed in ALLOWED_USER_IDS can use the runner. Add trusted developer UserIds explicitly. Keep test modules separate from production code.

## Adding an approved module

1. Add a ModuleScript directly under ServerStorage/AuthorizedTests.
2. Make it return a function that receives ctx.
3. Add its exact name to ALLOWED_MODULES in the server script.
4. Call it from the in-game editor using Runner.Run("YourModuleName").

Modules can use ctx:Log("message") and should call ctx:CheckCancelled() at safe points to support cooperative stopping.

## Windows companion

Requirements: Windows, Node.js 22, npm.

    npm install
    npm run dist

The NSIS installer is generated in dist/. GitHub Actions builds the installer on every push to main and on manual dispatch. Download the artifact named Roblox-Lua-Test-Runner-Windows from the latest successful Actions run.

## Safety notes

- No client injection, exploit executor, loadstring, arbitrary source evaluation, or external-game modification.
- The server validates UserId, command syntax, module name, class, and module location.
- The server-side allowlist is authoritative; hiding the GUI is not a security boundary.
- STOP is cooperative. A module must check ctx:CheckCancelled() periodically.
- Test only in experiences you own or are authorized to develop.

## License

MIT
