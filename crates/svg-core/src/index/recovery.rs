//! Opening the app's index at startup, replacing it only when it is damaged.

use std::ffi::OsString;
use std::path::{Path, PathBuf};

use crate::error::Result;

use super::Database;

/// Open the index at `path`. If SQLite reports it as damaged, move it aside and start a new
/// one. Every other failure (newer schema, locked, no permission, disk) is returned and the
/// files stay where they are, because they also hold the settings and the recent folders.
pub fn open_or_replace_corrupt(path: &Path) -> Result<Database> {
    match Database::open(path) {
        Err(e) if e.is_corrupt_database() => {
            let backup = move_aside(path)?;
            tracing::error!(
                "index {} is damaged ({e}); moved to {} and starting a new one",
                path.display(),
                backup.display()
            );
            Database::open(path)
        }
        other => other,
    }
}

fn with_suffix(path: &Path, suffix: &str) -> PathBuf {
    let mut s = OsString::from(path);
    s.push(suffix);
    PathBuf::from(s)
}

/// The index with its write-ahead log and shared-memory file. The index comes last, so a
/// failure never leaves an old log beside a new index.
fn file_set(path: &Path) -> [PathBuf; 3] {
    [
        with_suffix(path, "-wal"),
        with_suffix(path, "-shm"),
        path.to_path_buf(),
    ]
}

/// Move the index files to the first unused `index.corrupt`, `index.corrupt-2`, … name.
/// Either all files move or none do.
fn move_aside(path: &Path) -> std::io::Result<PathBuf> {
    let base = path.with_extension("corrupt");
    let backup = std::iter::once(base.clone())
        .chain((2u32..).map(|n| with_suffix(&base, &format!("-{n}"))))
        .find(|b| !file_set(b).iter().any(|f| f.exists()))
        .expect("an unused backup name");
    let mut moved: Vec<(PathBuf, PathBuf)> = Vec::new();
    for (from, to) in file_set(path).into_iter().zip(file_set(&backup)) {
        if !from.exists() {
            continue;
        }
        if let Err(e) = std::fs::rename(&from, &to) {
            for (from, to) in moved.iter().rev() {
                let _ = std::fs::rename(to, from);
            }
            return Err(e);
        }
        moved.push((from, to));
    }
    Ok(backup)
}
