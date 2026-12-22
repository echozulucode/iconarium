import { writeFile } from "node:fs/promises";
import WebDriver from "webdriver";

// tauri-driver implements the classic WebDriver protocol on loopback.
export async function startSession(port, application) {
  const driver = await WebDriver.newSession({
    hostname: "127.0.0.1",
    protocol: "http",
    path: "/",
    port,
    logLevel: "error",
    connectionRetryTimeout: 120_000,
    capabilities: { "tauri:options": { application } },
  });
  try {
    await driver.setTimeouts(undefined, undefined, 120_000);
  } catch (error) {
    await driver.deleteSession().catch(() => {});
    throw error;
  }
  return {
    find: (selector) => driver.findElement("css selector", selector),
    findAll: (selector) => driver.findElements("css selector", selector),
    async click(selector) {
      const element = await driver.findElement("css selector", selector);
      await driver.elementClick(element["element-6066-11e4-a52e-4f735466cecf"]);
    },
    // Only the runner's own functions become code. Pass values as protocol arguments.
    execute: (fn, ...args) => driver.executeScript(`return (${fn.toString()}).apply(null, arguments);`, args),
    performActions: (actions) => driver.performActions(actions),
    releaseActions: () => driver.releaseActions(),
    saveScreenshot: async (path) => writeFile(path, await driver.takeScreenshot(), "base64"),
    deleteSession: () => driver.deleteSession(),
  };
}
