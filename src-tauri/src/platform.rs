use super::*;
use std::process::Command;

pub fn platform() -> &'static str {
    if cfg!(windows)
        && System::kernel_version()
            .and_then(|s| s.split('.').next_back()?.parse::<u32>().ok())
            .unwrap_or_default()
            >= 10240
    {
        "windows"
    } else if cfg!(target_os = "linux") && System::distribution_id() == "nobara" {
        "nobara"
    } else {
        "unsupported"
    }
}
#[cfg(windows)]
fn ps(page: &str, change: Option<&Row>) -> Result<Vec<Value>> {
    use base64::{engine::general_purpose::STANDARD, Engine};
    use std::os::windows::process::CommandExt;
    use std::process::Stdio;
    let script = STANDARD.encode(
        include_str!("windows.ps1")
            .encode_utf16()
            .flat_map(u16::to_le_bytes)
            .collect::<Vec<_>>(),
    );
    let mut child = Command::new(
        PathBuf::from(std::env::var_os("SystemRoot").context("SystemRoot")?)
            .join(r"System32\WindowsPowerShell\v1.0\powershell.exe"),
    )
    .creation_flags(0x08000000)
    .args([
        "-NoProfile",
        "-NonInteractive",
        "-OutputFormat",
        "Text",
        "-EncodedCommand",
        &script,
    ])
    .stdin(Stdio::piped())
    .stdout(Stdio::piped())
    .stderr(Stdio::piped())
    .spawn()?;
    writeln!(
        child.stdin.take().context("stdin")?,
        "{}",
        json!({"page":page,"change":change})
    )?;
    let out = child.wait_with_output()?;
    ensure!(
        out.status.success(),
        "PowerShell: {}",
        String::from_utf8_lossy(&out.stderr)
    );
    if change.is_some() {
        return Ok(vec![]);
    }
    Ok(serde_json::from_slice(&out.stdout)?)
}
#[cfg(target_os = "linux")]
fn bash(action: &str, value: &str) -> Result<String> {
    let out = Command::new("/bin/bash")
        .env_remove("BASH_ENV")
        .env("LC_ALL", "C")
        .env("PATH", "/usr/bin:/bin")
        .args([
            "--norc",
            "-c",
            include_str!("nobara.sh"),
            "nexus",
            action,
            value,
        ])
        .output()?;
    ensure!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    Ok(String::from_utf8(out.stdout)?.trim().into())
}
pub fn inventory(page: &str) -> Result<Vec<Row>> {
    ensure!(platform() != "unsupported", "Unsupported OS");
    if page == "clean" {
        return crate::clean::scan();
    }
    #[cfg(windows)]
    {
        ensure!(
            matches!(
                page,
                "windows" | "gaming" | "startup" | "apps" | "protection"
            ),
            "Invalid page"
        );
        return Ok(serde_json::from_value(Value::Array(ps(page, None)?))?);
    }
    #[cfg(target_os = "linux")]
    {
        ensure!(page == "gaming", "Invalid page");
        let current = bash("current", "")?;
        let list = bash("list", "")?;
        return Ok(["balanced", "power-saver", "performance"]
            .into_iter()
            .filter(|p| {
                list.lines().any(|l| {
                    l.trim_start_matches([' ', '*'])
                        .starts_with(&format!("{p}:"))
                })
            })
            .map(|p| Row {
                id: format!("power:{p}"),
                label: p.into(),
                before: current.clone(),
                after: p.into(),
                undo: true,
            })
            .collect());
    }
}
pub fn apply(page: &str, r: &Row) -> Result<()> {
    if page == "clean" {
        return crate::clean::delete(r);
    }
    #[cfg(windows)]
    ps(page, Some(r))?;
    #[cfg(target_os = "linux")]
    {
        ensure!(
            page == "gaming" && bash("current", "")? == r.before,
            "State changed"
        );
        bash("set", &r.after)?;
        ensure!(bash("current", "")? == r.after, "Profile mismatch");
    }
    Ok(())
}
pub fn graphics() -> Result<Value> {
    #[cfg(windows)]
    {
        Ok(ps("gpu", None)?.pop().unwrap_or_default())
    }
    #[cfg(target_os = "linux")]
    {
        let values = bash("gpu", "")?;
        let mut lines = values.lines();
        Ok(
            json!({"name":lines.next(),"driver":lines.next(),"usage":lines.next().and_then(|s|s.parse::<u64>().ok()),"memory":lines.next().and_then(|s|s.parse::<u64>().ok())}),
        )
    }
}
