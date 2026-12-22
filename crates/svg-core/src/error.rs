use thiserror::Error;

#[derive(Debug, Error)]
pub enum CoreError {
    #[error("I/O error: {0}")]
    Io(#[from] std::io::Error),
    #[error("database error: {0}")]
    Db(#[from] rusqlite::Error),
    #[error("SVG parse error: {0}")]
    Parse(String),
    #[error("limit exceeded: {0}")]
    Limit(String),
    #[error("render error: {0}")]
    Render(String),
    #[error("invalid query: {0}")]
    Query(String),
    #[error("invalid input: {0}")]
    Invalid(String),
    #[error("index database schema v{found} is newer than this build (v{supported})")]
    NewerSchema { found: u32, supported: u32 },
    #[error("{0}")]
    Other(String),
}

impl CoreError {
    /// SQLite reported the file as damaged. Busy, permission and disk errors don't count.
    pub fn is_corrupt_database(&self) -> bool {
        use rusqlite::ErrorCode::{DatabaseCorrupt, NotADatabase};
        matches!(self, Self::Db(e)
            if matches!(e.sqlite_error_code(), Some(DatabaseCorrupt | NotADatabase)))
    }
}

pub type Result<T> = std::result::Result<T, CoreError>;
