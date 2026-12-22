import { act } from "react";
import { createRoot, type Root } from "react-dom/client";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import type { Backend } from "../api/backend";
import { setBackend } from "../app/backendRef";
import { buildItems } from "../components/AssetContextMenu";
import { useSelection } from "../stores/selectionStore";
import { useUi } from "../stores/uiStore";
import { useGalleryKeyboard } from "./useGalleryKeyboard";

const copyAssets = vi.fn(async () => {});
let root: Root;

function Gallery() {
  useGalleryKeyboard({ columns: 4, pageRows: 3, openMenuForFocus: () => {} });
  return null;
}

const select = (...ids: number[]) => useSelection.setState({ selected: new Set(ids), ordered: () => ids });
const press = async (shiftKey = false) => {
  window.dispatchEvent(new KeyboardEvent("keydown", { key: "c", ctrlKey: true, shiftKey, cancelable: true }));
  await vi.waitFor(() => expect(useUi.getState().toasts).toHaveLength(1));
  return useUi.getState().toasts[0].message;
};

beforeEach(() => {
  vi.stubGlobal("IS_REACT_ACT_ENVIRONMENT", true);
  copyAssets.mockClear();
  setBackend({ copyAssets } as unknown as Backend);
  useUi.setState({ toasts: [] });
  root = createRoot(document.createElement("div"));
  act(() => root.render(<Gallery />));
});

afterEach(() => {
  act(() => root.unmount());
  vi.unstubAllGlobals();
});

describe("copy shortcuts in the gallery", () => {
  // The backend publishes several "svg" items as a file list plus their paths.
  it("Ctrl+C copies several drawings as files and paths", async () => {
    select(3, 7);
    expect(await press()).toBe("Copied 2 files and their paths");
    expect(copyAssets).toHaveBeenCalledExactlyOnceWith([3, 7], "svg");
  });

  it("Ctrl+C copies a single drawing as SVG", async () => {
    select(3);
    expect(await press()).toBe("Copied SVG");
    expect(copyAssets).toHaveBeenCalledExactlyOnceWith([3], "svg");
  });

  it("Ctrl+Shift+C copies only the paths", async () => {
    select(3, 7);
    expect(await press(true)).toBe("Copied 2 paths");
    expect(copyAssets).toHaveBeenCalledExactlyOnceWith([3, 7], "path");
  });

  it("the menu for several drawings offers the same choices", () => {
    const entries = buildItems([3, 7], 3).filter((i) => "shortcut" in i && i.shortcut?.endsWith("C"));
    expect(entries.map((i) => "label" in i && i.label)).toEqual(["Copy Files", "Copy Paths"]);
  });
});
