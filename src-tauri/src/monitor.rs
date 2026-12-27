use super::*;
use std::sync::Mutex;
use sysinfo::{Components, Disks, ProcessesToUpdate};
#[derive(Default)]
pub struct Monitor(pub Mutex<System>);
#[tauri::command]
pub async fn sample(state: tauri::State<'_, Monitor>, processes: bool) -> Result<Value, String> {
    let mut s = state.0.lock().map_err(|e| e.to_string())?;
    let warm = !s.cpus().is_empty();
    s.refresh_cpu_all();
    s.refresh_memory();
    let disks = Disks::new_with_refreshed_list();
    let volumes:Vec<_>=disks.iter().filter(|d|d.total_space()>0).map(|d|json!({"name":d.mount_point(),"total":d.total_space(),"used":d.total_space()-d.available_space()})).collect();
    let temps: Vec<_> = Components::new_with_refreshed_list()
        .iter()
        .filter_map(|c| c.temperature().map(|t| json!([c.label(), t])))
        .collect();
    let mut apps = vec![];
    if processes {
        s.refresh_processes(ProcessesToUpdate::All, true);
        let mut p: Vec<_> = s.processes().values().collect();
        p.sort_unstable_by_key(|p| std::cmp::Reverse(p.memory()));
        apps = p
            .iter()
            .take(10)
            .map(|p| json!([p.name().to_string_lossy(), p.memory()]))
            .collect();
    }
    Ok(
        json!({"platform":platform::platform(),"os":System::long_os_version(),"cpu":s.cpus().first().map(|c|c.brand()),"mhz":s.cpus().first().map(|c|c.frequency()),"load":warm.then(||s.global_cpu_usage()),"total":s.total_memory(),"ram":s.used_memory(),"uptime":System::uptime(),"volumes":volumes,"temps":temps,"apps":apps}),
    )
}
