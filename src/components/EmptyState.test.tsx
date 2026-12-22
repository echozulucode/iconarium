import { act } from "react";
import { createRoot, type Root } from "react-dom/client";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import type { Backend } from "../api/backend";
import { AppError } from "../api/errors";
import { setBackend } from "../app/backendRef";
import { useLibrary } from "../stores/libraryStore";
import { useUi } from "../stores/uiStore";
import { NoLibrary } from "./EmptyState";

const PATH = "E:\\Shared\\icons";
const lib = (id: number, path: string) => ({ id, path, displayName: path.split("\\").pop()!, createdAt: 0, lastOpened: 0, lastScan: null });
let root: Root;
let host: HTMLDivElement;

function show(status: "checking" | "missing" | "failed" | null, message: string | null = null) {
  useLibrary.setState({
    library: null,
    lastLibrary: status && { path: PATH, displayName: "icons", status, message },
    recent: [lib(1, PATH), lib(2, "C:\\other")],
    opening: false,
  });
  act(() => root.render(<NoLibrary />));
}
const button = (label: string) => [...host.querySelectorAll("button")].find((b) => b.textContent?.includes(label));

beforeEach(() => {
  vi.stubGlobal("IS_REACT_ACT_ENVIRONMENT", true);
  useUi.setState({ toasts: [] });
  host = document.body.appendChild(document.createElement("div"));
  root = createRoot(host);
});
afterEach(() => {
  act(() => root.unmount());
  host.remove();
  vi.unstubAllGlobals();
});

describe("NoLibrary", () => {
  it("invites the user to open a first library", () => {
    show(null);
    expect(host.querySelector("h1")?.textContent).toBe("Open an SVG library");
    expect(host.querySelector("[role=alert]")).toBeNull();
  });

  it("names a missing folder, announces it and lists the others", () => {
    show("missing");
    const alert = host.querySelector("[role=alert]")!;
    expect(alert.querySelector("h1")?.textContent).toBe("Can't find “icons”");
    expect(alert.textContent).toContain(PATH);
    expect(button("Choose another folder")).toBeDefined();
    expect(host.querySelectorAll("li")).toHaveLength(1);
    expect(host.querySelector("li")?.textContent).toContain("C:\\other");
  });

  it("shows the reason when the folder can't be opened", () => {
    show("failed", "Access is denied.");
    expect(host.querySelector("[role=alert]")?.textContent).toContain("Can't open “icons”");
    expect(host.querySelector("[role=alert]")?.textContent).toContain("Access is denied.");
  });

  it("offers another folder, but no retry, while a slow drive is checked", () => {
    show("checking");
    expect(host.querySelector("[role=status]")?.textContent).toContain("Looking for “icons”");
    expect(button("Retry")).toBeUndefined();
    expect(button("Choose another folder")).toBeDefined();
  });

  it("retries the same folder and keeps the explanation when it fails again", async () => {
    const openLibrary = vi.fn(async () => Promise.reject(new AppError("not_found", "Folder not found")));
    setBackend({ openLibrary } as unknown as Backend);
    show("missing");
    await act(async () => button("Retry")!.click());
    expect(openLibrary).toHaveBeenCalledExactlyOnceWith(PATH);
    expect(host.querySelector("h1")?.textContent).toContain("Can't find");
    expect(useUi.getState().toasts[0].detail).toBe("Folder not found");
  });
});
