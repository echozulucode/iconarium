//! What the user sees when the index cannot be opened: a native dialog, then a clean exit.
//! The files are left alone, because the index also holds the settings and recent folders.

use std::path::Path;
use svg_core::CoreError;
use tauri::{AppHandle, Manager};
use tauri_plugin_dialog::{DialogExt, MessageDialogButtons, MessageDialogKind};
use tauri_plugin_opener::OpenerExt;

const RELEASES_URL: &str = "https://github.com/echozulucode/iconarium/releases/latest";

struct Notice {
    title: &'static str,
    message: String,
    /// Offer to open the download page.
    offer_update: bool,
}

fn notice(error: &CoreError, db_path: &Path) -> Notice {
    if matches!(error, CoreError::NewerSchema { .. }) {
        return Notice {
            title: "Update Iconarium",
            message: "Your library index was made by a newer version of Iconarium. \
                      Install the latest version to open it.\n\n\
                      Your settings and recent folders have not been changed."
                .into(),
            offer_update: true,
        };
    }
    Notice {
        title: "Iconarium can't start",
        message: format!(
            "Iconarium could not open its library index:\n{}\n\n{error}\n\n\
             The index has not been changed. Close any other program that is using it, \
             check that you can write to this folder, then start Iconarium again.",
            db_path.display()
        ),
        offer_update: false,
    }
}

/// Explain why the index can't be used, then exit once the dialog is closed.
pub fn report_and_exit(app: &AppHandle, error: &CoreError, db_path: &Path) {
    tracing::error!("opening index {} failed: {error}", db_path.display());
    if let Some(window) = app.get_webview_window("main") {
        let _ = window.hide();
    }
    let n = notice(error, db_path);
    let buttons = if n.offer_update {
        MessageDialogButtons::OkCancelCustom("Get the update".into(), "Close".into())
    } else {
        MessageDialogButtons::OkCustom("Close".into())
    };
    let handle = app.clone();
    // Not the blocking variant: setup runs on the main thread, which shows the dialog.
    app.dialog()
        .message(n.message)
        .title(n.title)
        .kind(if n.offer_update {
            MessageDialogKind::Warning
        } else {
            MessageDialogKind::Error
        })
        .buttons(buttons)
        .show(move |confirmed| {
            if confirmed && n.offer_update {
                if let Err(e) = handle.opener().open_url(RELEASES_URL, None::<&str>) {
                    tracing::error!("opening {RELEASES_URL}: {e}");
                }
            }
            handle.exit(0);
        });
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn only_a_newer_index_offers_the_update() {
        let path = Path::new("index.sqlite3");
        let newer = notice(
            &CoreError::NewerSchema {
                found: 2,
                supported: 1,
            },
            path,
        );
        assert!(newer.offer_update);
        assert!(newer.message.contains("newer version of Iconarium"));

        let denied = std::io::Error::from(std::io::ErrorKind::PermissionDenied);
        let other = notice(&CoreError::Io(denied), path);
        assert!(!other.offer_update);
        assert!(other.message.contains("index.sqlite3"));
        assert!(other.message.contains("permission denied"));
    }
}
