use super::*;
use std::time::Duration;
fn roots() -> Result<Vec<(String, PathBuf)>> {
    #[cfg(windows)]
    let base = PathBuf::from(std::env::var_os("LOCALAPPDATA").context("LOCALAPPDATA")?);
    #[cfg(target_os = "linux")]
    let base = PathBuf::from(std::env::var_os("HOME").context("HOME")?);
    #[cfg(windows)]
    let roots = vec![
        ("tmp".into(), base.join("Temp")),
        ("cache".into(), base.join("D3DSCache")),
    ];
    #[cfg(target_os = "linux")]
    let roots = vec![
        ("tmp".into(), base.join(".local/state/nobara-optimizer/tmp")),
        ("cache".into(), base.join(".cache/thumbnails/normal")),
    ];
    Ok(roots)
}
fn safe(m: &fs::Metadata) -> bool {
    #[cfg(windows)]
    {
        use std::os::windows::fs::MetadataExt;
        if m.file_attributes() & 1024 != 0 {
            return false;
        }
    }
    !m.is_symlink()
}
pub(crate) fn candidate(group: &str, path: &std::path::Path) -> Option<Row> {
    let name = path.file_name()?.to_str()?;
    let allowed = match (cfg!(windows), group) {
        (true, "tmp") => name.to_ascii_lowercase().ends_with(".tmp"),
        (true, "cache") => name.ends_with(".bin"),
        (false, "tmp") => name.starts_with("probe.") && name.len() == 14,
        (false, "cache") => name.ends_with(".png"),
        _ => false,
    };
    let m = path.symlink_metadata().ok()?;
    let time = m.modified().ok()?;
    if !allowed || !safe(&m) || !m.is_file() || time.elapsed().ok()? < Duration::from_secs(604800) {
        return None;
    }
    Some(Row {
        id: format!(
            "{group}:{}:{name}",
            time.duration_since(UNIX_EPOCH).ok()?.as_nanos()
        ),
        label: path.to_str()?.into(),
        before: m.len().to_string(),
        after: "delete".into(),
        undo: false,
    })
}
pub fn scan() -> Result<Vec<Row>> {
    let mut rows = vec![];
    for (group, dir) in roots()? {
        if !dir.exists()
            || !dir
                .ancestors()
                .all(|p| p.symlink_metadata().is_ok_and(|m| safe(&m)))
        {
            continue;
        }
        for entry in fs::read_dir(dir)? {
            if let Some(r) = candidate(&group, &entry?.path()) {
                rows.push(r)
            }
        }
    }
    Ok(rows)
}
pub fn delete(row: &Row) -> Result<()> {
    ensure!(scan()?.contains(row), "File changed");
    fs::remove_file(&row.label)?;
    Ok(())
}
