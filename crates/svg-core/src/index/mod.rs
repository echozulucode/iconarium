//! Persistent SQLite index. Owned by agent B2.
pub mod database;
pub mod migrations;
pub mod recovery;
pub use database::Database;
