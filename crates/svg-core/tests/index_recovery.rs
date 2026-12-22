//! Startup must never discard an index that is not damaged: it holds the user's settings.

use std::collections::BTreeMap;
use std::path::{Path, PathBuf};

use rusqlite::Connection;
use svg_core::config::Settings;
use svg_core::index::recovery::open_or_replace_corrupt;
use svg_core::index::{migrations, Database};
use svg_core::CoreError;

const NEWER: u32 = 999;

fn index_in(dir: &tempfile::TempDir) -> PathBuf {
    let path = dir.path().join("index.sqlite3");
    let mut db = Database::open(&path).unwrap();
    let settings = Settings {
        scan_batch_size: 77,
        ..Settings::default()
    };
    db.save_settings(&settings).unwrap();
    path
}

/// Every file in the folder with its content.
fn files(dir: &Path) -> BTreeMap<String, Vec<u8>> {
    std::fs::read_dir(dir)
        .unwrap()
        .map(|e| e.unwrap())
        .map(|e| {
            (
                e.file_name().into_string().unwrap(),
                std::fs::read(e.path()).unwrap(),
            )
        })
        .collect()
}

fn assert_newer(r: svg_core::error::Result<Database>) {
    match r {
        Err(CoreError::NewerSchema { found, supported }) => {
            assert_eq!((found, supported), (NEWER, migrations::latest_version()));
        }
        other => panic!("expected NewerSchema, got {other:?}"),
    }
}

#[test]
fn newer_index_is_refused_and_no_file_changes() {
    for journal in ["WAL", "DELETE"] {
        let dir = tempfile::tempdir().unwrap();
        let path = index_in(&dir);
        {
            let c = Connection::open(&path).unwrap();
            let _: String = c
                .query_row(&format!("PRAGMA journal_mode = {journal}"), [], |r| {
                    r.get(0)
                })
                .unwrap();
            c.pragma_update(None, "user_version", NEWER).unwrap();
        }
        let before = files(dir.path());
        assert_newer(Database::open(&path));
        assert_newer(open_or_replace_corrupt(&path));
        assert!(files(dir.path()) == before, "{journal}: files changed");
    }
}

/// A newer app that did not close cleanly leaves its schema version in the write-ahead log.
#[test]
fn newer_version_in_the_write_ahead_log_is_refused_and_kept() {
    let src = tempfile::tempdir().unwrap();
    let path = index_in(&src);
    let writer = Connection::open(&path).unwrap();
    writer.pragma_update(None, "user_version", NEWER).unwrap();

    // Copy the files as a crash would leave them, while the writer is still open.
    let dir = tempfile::tempdir().unwrap();
    for name in ["index.sqlite3", "index.sqlite3-wal"] {
        std::fs::copy(src.path().join(name), dir.path().join(name)).unwrap();
    }
    let before = files(dir.path());
    assert!(!before["index.sqlite3-wal"].is_empty());

    let copy = dir.path().join("index.sqlite3");
    assert_newer(open_or_replace_corrupt(&copy));
    let after = files(dir.path());
    for name in ["index.sqlite3", "index.sqlite3-wal"] {
        assert!(after[name] == before[name], "{name} changed");
    }
    assert!(!after.keys().any(|k| k.contains("corrupt")));
}

#[test]
fn file_that_is_not_a_database_is_moved_aside_with_its_sidecars() {
    let dir = tempfile::tempdir().unwrap();
    let path = dir.path().join("index.sqlite3");
    let junk = vec![b'x'; 8192];
    // An earlier backup must survive.
    std::fs::write(dir.path().join("index.corrupt"), b"earlier").unwrap();
    std::fs::write(&path, &junk).unwrap();
    std::fs::write(dir.path().join("index.sqlite3-wal"), b"old log").unwrap();
    std::fs::write(dir.path().join("index.sqlite3-shm"), b"old shm").unwrap();

    let err = Database::open(&path).unwrap_err();
    assert!(err.is_corrupt_database(), "{err}");

    let db = open_or_replace_corrupt(&path).unwrap();
    assert_eq!(db.schema_version().unwrap(), migrations::latest_version());
    let after = files(dir.path());
    assert_eq!(after["index.corrupt"], b"earlier");
    assert!(after["index.corrupt-2"] == junk);
    assert_eq!(after["index.corrupt-2-wal"], b"old log");
    // SQLite may rebuild this one while it tries to open the file.
    assert!(after.contains_key("index.corrupt-2-shm"));
}

#[test]
fn damaged_index_is_replaced() {
    let dir = tempfile::tempdir().unwrap();
    let path = index_in(&dir);
    // Keep the header page's magic and version, but destroy the schema that follows it.
    let mut bytes = std::fs::read(&path).unwrap();
    bytes[100..4096].fill(0xff);
    std::fs::write(&path, &bytes).unwrap();

    let err = Database::open(&path).unwrap_err();
    assert!(err.is_corrupt_database(), "{err}");
    assert!(open_or_replace_corrupt(&path).is_ok());
    assert!(files(dir.path())["index.corrupt"] == bytes);
}

#[test]
fn locked_index_is_kept() {
    let dir = tempfile::tempdir().unwrap();
    let path = index_in(&dir);
    let holder = Connection::open(&path).unwrap();
    holder
        .execute_batch("PRAGMA locking_mode = EXCLUSIVE; BEGIN EXCLUSIVE; COMMIT;")
        .unwrap();
    let err = open_or_replace_corrupt(&path).unwrap_err();
    assert!(!err.is_corrupt_database(), "{err}");
    assert!(!matches!(err, CoreError::NewerSchema { .. }));
    drop(holder);

    assert!(!files(dir.path()).keys().any(|k| k.contains("corrupt")));
    let db = open_or_replace_corrupt(&path).unwrap();
    assert_eq!(db.load_settings().unwrap().scan_batch_size, 77);
}

#[test]
fn unreadable_index_is_kept() {
    let dir = tempfile::tempdir().unwrap();
    // A folder in place of the file fails to open on every platform.
    let path = dir.path().join("index.sqlite3");
    std::fs::create_dir(&path).unwrap();
    let err = open_or_replace_corrupt(&path).unwrap_err();
    assert!(!err.is_corrupt_database(), "{err}");
    assert!(path.is_dir());
}
