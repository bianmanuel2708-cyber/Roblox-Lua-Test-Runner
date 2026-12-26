const { app, BrowserWindow, ipcMain, shell } = require("electron");
const path = require("node:path");
const fs = require("node:fs/promises");

const ROOT = app.getAppPath();
const SCRIPT_FILES = {
  server: path.join(ROOT, "roblox", "LuaTestRunner.server.lua"),
  client: path.join(ROOT, "roblox", "LuaTestUI.client.lua"),
  math: path.join(ROOT, "roblox", "tests", "Test_Math.lua"),
  playerData: path.join(ROOT, "roblox", "tests", "Test_PlayerData.lua")
};

function createWindow() {
  const win = new BrowserWindow({
    width: 1040,
    height: 760,
    minWidth: 820,
    minHeight: 620,
    backgroundColor: "#10141c",
    title: "Roblox Lua Test Runner",
    webPreferences: {
      preload: path.join(__dirname, "preload.js"),
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true
    }
  });

  win.loadFile(path.join(__dirname, "index.html"));
}

ipcMain.handle("scripts:get", async (_event, key) => {
  if (typeof key !== "string" || !Object.hasOwn(SCRIPT_FILES, key)) {
    throw new Error("Archivo no autorizado.");
  }
  return fs.readFile(SCRIPT_FILES[key], "utf8");
});

ipcMain.handle("docs:open-repo", async () => {
  await shell.openExternal("https://github.com/bianmanuel2708-cyber/Roblox-Lua-Test-Runner");
});

app.whenReady().then(() => {
  createWindow();
  app.on("activate", () => {
    if (BrowserWindow.getAllWindows().length === 0) createWindow();
  });
});

app.on("window-all-closed", () => {
  if (process.platform !== "darwin") app.quit();
});
