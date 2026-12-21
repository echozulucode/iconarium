// Accessible names from SizeToggle in TopBar.tsx.
const labels = new Map([
  ["small", "Small thumbnails"],
  ["medium", "Medium thumbnails"],
  ["large", "Large thumbnails"],
]);

export function thumbnailRadio(size) {
  const name = labels.get(size?.toLowerCase());
  if (!name) throw new Error("--size must be small, medium or large");
  return { name, exact: true };
}
