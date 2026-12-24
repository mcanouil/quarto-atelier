/**
 * atelier - style probe for the check hooks
 * Opens a page in a headless Chromium browser through the DevTools protocol,
 * with the window size, the media type and the media features of a case, runs
 * the assertion of the case in the page, and prints one line for each fault.
 * Prints "done" last, so a probe that stops early cannot pass.
 *
 * Usage: node css-probe.mjs <browser> <page.html> <case.js> <settings-json>
 * The settings are width, height, media ("screen" or "print"), scheme ("light"
 * or "dark"), forced (true for forced colours), query, and focus, the selector
 * of an element that takes the keyboard focus state.
 * The case file is the body of an async function that answers an array of
 * fault lines.
 *
 * @license MIT
 * @copyright 2026 Mickaël Canouil
 * @author Mickaël Canouil
 */
import { spawn } from "node:child_process";
import { mkdtempSync, readFileSync, rmSync, existsSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { pathToFileURL } from "node:url";

const [browser, page, caseFile, json = "{}"] = process.argv.slice(2);
const settings = { width: 1440, height: 900, media: "screen", scheme: "light", forced: false, query: "", ...JSON.parse(json) };
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
const profile = mkdtempSync(join(tmpdir(), "css-probe-"));
const child = spawn(browser, [
  "--headless=new", "--disable-gpu", "--no-first-run", "--use-mock-keychain", "--hide-scrollbars",
  "--allow-file-access-from-files", "--remote-debugging-port=0", `--user-data-dir=${profile}`, "about:blank",
], { stdio: "ignore" });

async function run() {
  const portFile = join(profile, "DevToolsActivePort");
  let target = null;
  for (let i = 0; i < 300 && target === null; i++) {
    try {
      const port = existsSync(portFile) ? readFileSync(portFile, "utf8").split("\n")[0].trim() : "";
      if (port) target = await (await fetch(`http://127.0.0.1:${port}/json/new?about:blank`, { method: "PUT" })).json();
    } catch {
      // The browser can write the port file before it listens on the port.
    }
    if (target === null) await sleep(100);
  }
  if (target === null) throw new Error("no DevTools target after 30 s");
  const socket = new WebSocket(target.webSocketDebuggerUrl);
  await new Promise((resolve, reject) => { socket.onopen = resolve; socket.onerror = reject; });
  let id = 0;
  const pending = new Map();
  socket.onmessage = (event) => {
    const message = JSON.parse(event.data);
    pending.get(message.id)?.(message);
    pending.delete(message.id);
  };
  const send = (method, params = {}) => new Promise((resolve) => {
    id += 1;
    pending.set(id, resolve);
    socket.send(JSON.stringify({ id, method, params }));
  });
  await send("Emulation.setDeviceMetricsOverride", { width: settings.width, height: settings.height, deviceScaleFactor: 1, mobile: false });
  const features = [
    { name: "prefers-color-scheme", value: settings.scheme },
    { name: "prefers-reduced-motion", value: "reduce" },
    { name: "forced-colors", value: settings.forced ? "active" : "none" },
  ];
  await send("Emulation.setEmulatedMedia", { features });
  await send("Page.enable");
  await send("Page.navigate", { url: pathToFileURL(page).href + settings.query });
  await sleep(2000);
  // Print is emulated after the load, as a reader prints a page they have read.
  await send("Emulation.setEmulatedMedia", { media: settings.media, features });
  if (settings.focus) {
    await send("DOM.enable");
    await send("CSS.enable");
    const root = (await send("DOM.getDocument")).result.root;
    const found = (await send("DOM.querySelector", { nodeId: root.nodeId, selector: settings.focus })).result.nodeId;
    if (!found) throw new Error(`nothing matches ${settings.focus}`);
    await send("CSS.forcePseudoState", { nodeId: found, forcedPseudoClasses: ["focus", "focus-visible"] });
  }
  await sleep(500);
  const expression = `(async () => { ${readFileSync(caseFile, "utf8")} })()`;
  const answer = await send("Runtime.evaluate", { expression, returnByValue: true, awaitPromise: true });
  if (answer.result.exceptionDetails) throw new Error(answer.result.exceptionDetails.exception?.description ?? "evaluation failed");
  return answer.result.result.value;
}

let status = 0;
try {
  const faults = await run();
  process.stdout.write([...faults, "done"].join("\n") + "\n");
} catch (error) {
  console.error(`css-probe: ${error.message}`);
  status = 1;
}
const closed = new Promise((resolve) => child.once("exit", resolve));
child.kill();
await closed;
rmSync(profile, { recursive: true, force: true, maxRetries: 5, retryDelay: 100 });
process.exitCode = status;
