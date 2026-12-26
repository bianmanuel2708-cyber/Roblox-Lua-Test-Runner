const { contextBridge, ipcRenderer, clipboard } = require("electron");

contextBridge.exposeInMainWorld("runnerCompanion", {
  getScript: (key) => ipcRenderer.invoke("scripts:get", key),
  copyText: (text) => {
    if (typeof text !== "string" || text.length > 100000) {
      throw new Error("Contenido no válido.");
    }
    clipboard.writeText(text);
    return true;
  },
  openRepository: () => ipcRenderer.invoke("docs:open-repo")
});