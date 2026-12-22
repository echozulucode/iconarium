import assert from "node:assert/strict";
import { once } from "node:events";
import { mkdtemp, readFile, rm } from "node:fs/promises";
import { createServer } from "node:http";
import { tmpdir } from "node:os";
import { join } from "node:path";
import test from "node:test";
import { startSession } from "./session.mjs";

test("the desktop runner uses classic WebDriver with the Tauri application capability", async (t) => {
  const dir = await mkdtemp(join(tmpdir(), "iconarium-session-"));
  t.after(() => rm(dir, { recursive: true, force: true }));
  const requests = [];
  const element = { "element-6066-11e4-a52e-4f735466cecf": "first" };
  const server = createServer(async (req, res) => {
    let text = "";
    for await (const part of req) text += part;
    requests.push([req.method, req.url, text && JSON.parse(text)]);
    let value = null;
    if (req.url === "/session") value = { sessionId: "fixture", capabilities: { browserName: "wry" } };
    if (req.url.endsWith("/execute/sync")) value = { ok: true };
    if (req.url.endsWith("/screenshot")) value = "iVBORw==";
    if (req.url.endsWith("/element")) value = element;
    if (req.url.endsWith("/elements")) value = [element];
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(JSON.stringify({ value }));
  });
  server.listen(0, "127.0.0.1");
  await once(server, "listening");
  t.after(() => { server.close(); server.closeAllConnections(); });
  const client = await startSession(server.address().port, "fixture-app");
  const arg = { name: "sample ' A" };
  assert.deepEqual(await client.execute((data) => data, arg), { ok: true });
  await client.performActions([]);
  await client.releaseActions();
  await client.saveScreenshot(join(dir, "shot.png"));
  assert.deepEqual(await client.findAll("button"), [element]);
  const button = await client.find("button");
  await client.execute((el) => el.getBoundingClientRect(), button);
  await client.click("button");
  await client.deleteSession();
  assert.deepEqual(requests.map(([method, url]) => [method, url]), [
    ["POST", "/session"], ["POST", "/session/fixture/timeouts"],
    ["POST", "/session/fixture/execute/sync"], ["POST", "/session/fixture/actions"],
    ["DELETE", "/session/fixture/actions"], ["GET", "/session/fixture/screenshot"],
    ["POST", "/session/fixture/elements"], ["POST", "/session/fixture/element"],
    ["POST", "/session/fixture/execute/sync"], ["POST", "/session/fixture/element"],
    ["POST", "/session/fixture/element/first/click"],
    ["DELETE", "/session/fixture"],
  ]);
  assert.equal(requests[0][2].capabilities.alwaysMatch["tauri:options"].application, "fixture-app");
  assert.deepEqual(requests[1][2], { script: 120_000 });
  assert.deepEqual(requests[2][2].args, [arg]);
  assert.deepEqual(requests[6][2], { using: "css selector", value: "button" });
  assert.deepEqual(requests[8][2].args, [element]);
  assert.ok(!requests[2][2].script.includes(arg.name));
  assert.deepEqual(await readFile(join(dir, "shot.png")), Buffer.from([137, 80, 78, 71]));
});
