#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]
use anyhow::{ensure, Context, Result};
use serde::{Deserialize, Serialize};
use serde_json::{json, Value};
use std::{
    fs,
    io::Write,
    path::PathBuf,
    time::{SystemTime, UNIX_EPOCH},
};
use sysinfo::System;
use tauri::Manager;
mod clean;
mod engine;
mod monitor;
mod platform;
use engine::Row;
#[tauri::command]
async fn request(
    app: tauri::AppHandle,
    action: String,
    page: String,
    rows: Vec<Row>,
    restore: Option<usize>,
) -> Result<Value, String> {
    tauri::async_runtime::spawn_blocking(move || -> Result<Value> {
        match action.as_str() {
            "export" => engine::locked(app.path().app_local_data_dir()?, |store| {
                let filename = format!(
                    "nexus-{}.json",
                    SystemTime::now().duration_since(UNIX_EPOCH)?.as_millis()
                );
                let path = app.path().download_dir()?.join(filename);
                let file = fs::File::options()
                    .write(true)
                    .create_new(true)
                    .open(&path)?;
                serde_json::to_writer_pretty(&file, &store.records)?;
                file.sync_all()?;
                Ok(json!(path))
            }),
            "graphics" => platform::graphics(),
            "inventory" => Ok(json!(platform::inventory(&page)?)),
            "history" | "simulate" | "confirm" => {
                engine::locked(app.path().app_local_data_dir()?, |store| {
                    if action != "history" {
                        store.execute(
                            &page,
                            rows,
                            action == "simulate",
                            restore,
                            platform::inventory,
                            platform::apply,
                        )?
                    }
                    Ok(json!(store))
                })
            }
            _ => anyhow::bail!("Denied"),
        }
    })
    .await
    .map_err(|e| e.to_string())?
    .map_err(|e| format!("{e:#}"))
}
fn main() {
    tauri::Builder::default()
        .manage(monitor::Monitor::default())
        .invoke_handler(tauri::generate_handler![monitor::sample, request])
        .run(tauri::generate_context!())
        .expect("Nexus");
}
#[cfg(test)]
mod tests;
