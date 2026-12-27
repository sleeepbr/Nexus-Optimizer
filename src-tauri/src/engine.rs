use super::*;
use fs2::FileExt;
use sha2::{Digest, Sha256};
use std::collections::HashSet;
#[derive(Serialize, Deserialize, Clone, Debug, PartialEq)]
#[serde(deny_unknown_fields)]
pub struct Row {
    pub id: String,
    pub label: String,
    pub before: String,
    pub after: String,
    pub undo: bool,
}
#[derive(Serialize, Deserialize, Clone)]
pub struct Record {
    time: u64,
    page: String,
    row: Row,
    status: String,
}
#[derive(Serialize)]
pub struct Store {
    pub(crate) records: Vec<Record>,
    path: PathBuf,
}
fn digest(data: &[Record]) -> Result<String> {
    Ok(format!("{:x}", Sha256::digest(serde_json::to_vec(data)?)))
}
impl Store {
    pub fn load(path: PathBuf) -> Result<Self> {
        let records = if path.try_exists()? {
            let (entries, hash): (Vec<Record>, String) = serde_json::from_slice(&fs::read(&path)?)?;
            ensure!(digest(&entries)? == hash, "Backup integrity error");
            entries
        } else {
            vec![]
        };
        Ok(Self { records, path })
    }
    fn save(&self) -> Result<()> {
        let mut tmp = tempfile::NamedTempFile::new_in(self.path.parent().context("path")?)?;
        serde_json::to_writer(&mut tmp, &(&self.records, digest(&self.records)?))?;
        tmp.as_file().sync_all()?;
        tmp.persist(&self.path)?;
        Ok(())
    }
    pub fn execute(
        &mut self,
        page: &str,
        rows: Vec<Row>,
        simulation: bool,
        restore: Option<usize>,
        inventory: impl Fn(&str) -> Result<Vec<Row>>,
        apply: impl Fn(&str, &Row) -> Result<()>,
    ) -> Result<()> {
        ensure!(!rows.is_empty() && rows.len() <= 200, "1–200");
        let mut seen = HashSet::new();
        let current = inventory(page)?;
        for row in &rows {
            ensure!(
                seen.insert(&row.id) && !row.after.is_empty() && row.before != row.after,
                "Invalid operation"
            );
            if let Some(i) = restore {
                let record = self.records.get(i).context("Backup missing")?;
                let original = &record.row;
                ensure!(
                    rows.len() == 1
                        && record.page == page
                        && original.undo
                        && record.status == "ok"
                        && row.undo
                        && original.id == row.id
                        && original.label == row.label
                        && original.after == row.before
                        && original.before == row.after,
                    "Invalid backup"
                );
                ensure!(
                    current.iter().any(|r| r.id == row.id
                        && r.label == row.label
                        && r.before == row.before
                        && r.undo),
                    "State changed"
                );
            } else {
                ensure!(current.contains(row), "State changed")
            }
        }
        ensure!(
            rows.iter().filter(|r| r.id.starts_with("power:")).count() <= 1,
            "One profile"
        );
        let start = self.records.len();
        for row in rows {
            self.records.push(Record {
                time: SystemTime::now().duration_since(UNIX_EPOCH)?.as_millis() as u64,
                page: page.into(),
                row: row.clone(),
                status: if simulation { "dry-run" } else { "pending" }.into(),
            });
        }
        self.save()?;
        if !simulation {
            for i in start..self.records.len() {
                if self.records[i].status != "pending" {
                    continue;
                }
                let result = apply(page, &self.records[i].row);
                self.records[i].status = match &result {
                    Ok(_) => "ok".into(),
                    Err(e) => format!("error: {e}"),
                };
                if result.is_err() {
                    for skipped in &mut self.records[i + 1..] {
                        skipped.status = "skipped".into();
                    }
                }
                self.save()?;
                result?;
            }
        }
        Ok(())
    }
}
pub fn locked(dir: PathBuf, f: impl FnOnce(&mut Store) -> Result<Value>) -> Result<Value> {
    fs::create_dir_all(&dir)?;
    let lock = fs::File::options()
        .write(true)
        .create(true)
        .truncate(false)
        .open(dir.join("activity.lock"))?;
    lock.try_lock_exclusive()?;
    let mut store = Store::load(dir.join("activity.json"))?;
    f(&mut store)
}
