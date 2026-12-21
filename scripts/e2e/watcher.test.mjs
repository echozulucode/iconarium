import assert from "node:assert/strict";
import test from "node:test";
import { WATCHED_ASSET_QUERY } from "./watcher.mjs";

assert.ok(WATCHED_ASSET_QUERY.startsWith("re:"));
const watched = new RegExp(WATCHED_ASSET_QUERY.slice(3));

test("watcher finds the first fixture at the root or in a folder", () => {
  assert.match("e2e-added-1.svg", watched);
  assert.match("library/controls/e2e-added-1.svg", watched);
});

test("watcher requires the complete basename and literal extension separator", () => {
  for (const name of ["e2e-added-2.svg", "e2e-added-1xsvg", "old-e2e-added-1.svg", "e2e-added-1.svg.bak"]) {
    assert.doesNotMatch(`controls/${name}`, watched);
  }
});
