const tabs = [...document.querySelectorAll(".tab")];
const panels = [...document.querySelectorAll(".panel")];
const scriptButtons = [...document.querySelectorAll(".script-choice")];
const codeView = document.getElementById("codeView");
const fileName = document.getElementById("fileName");

const names = {
  server: "LuaTestRunner.server.lua",
  client: "LuaTestUI.client.lua",
  math: "Test_Math.lua",
  playerData: "Test_PlayerData.lua"
};

let currentKey = "server";
let currentCode = "";

function showTab(name) {
  tabs.forEach((button) => button.classList.toggle("active", button.dataset.tab === name));
  panels.forEach((panel) => panel.classList.toggle("active", panel.id === name));
}

tabs.forEach((button) => button.addEventListener("click", () => showTab(button.dataset.tab)));
document.getElementById("goInstall").addEventListener("click", () => showTab("install"));
document.getElementById("openRepo").addEventListener("click", () => window.runnerCompanion.openRepository());

async function loadScript(key) {
  currentKey = key;
  fileName.textContent = names[key];
  codeView.textContent = "Cargando…";
  scriptButtons.forEach((button) => button.classList.toggle("selected", button.dataset.script === key));
  try {
    currentCode = await window.runnerCompanion.getScript(key);
    codeView.textContent = currentCode;
  } catch (error) {
    currentCode = "";
    codeView.textContent = "No se pudo cargar el archivo: " + error.message;
  }
}

scriptButtons.forEach((button) => button.addEventListener("click", () => loadScript(button.dataset.script)));
document.getElementById("copyCode").addEventListener("click", () => {
  if (!currentCode) return;
  window.runnerCompanion.copyText(currentCode);
  document.getElementById("copyCode").textContent = "Copiado";
  setTimeout(() => document.getElementById("copyCode").textContent = "Copiar código", 1400);
});

loadScript(currentKey);