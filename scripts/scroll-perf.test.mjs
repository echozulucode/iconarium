import assert from "node:assert/strict";
import { test } from "node:test";
import { thumbnailRadio } from "./thumbnail-radio.mjs";

test("gallery sizes select the exact thumbnail radio by accessible name", () => {
  for (const [size, name] of [
    ["small", "Small thumbnails"],
    ["MEDIUM", "Medium thumbnails"],
    ["Large", "Large thumbnails"],
  ]) {
    assert.deepEqual(thumbnailRadio(size), { name, exact: true });
  }
});

test("missing values, partial names and patterns cannot select a radio", () => {
  for (const value of [undefined, "", "s", "tiny", "small|medium", "large.*"]) {
    assert.throws(() => thumbnailRadio(value), /--size must be small, medium or large/);
  }
});
