use super::*;
fn row() -> Row {
    Row {
        id: "game".into(),
        label: "mock".into(),
        before: "0".into(),
        after: "1".into(),
        undo: true,
    }
}
#[test]
fn simulated_then_restore() {
    let dir = tempfile::tempdir().unwrap();
    let path = dir.path().join("log");
    let mut s = engine::Store::load(path.clone()).unwrap();
    let inventory = |_: &str| Ok(vec![row()]);
    s.execute(
        "gaming",
        vec![row()],
        true,
        None,
        inventory,
        |_, _| panic!(),
    )
    .unwrap();
    s.execute("gaming", vec![row()], false, None, inventory, |_, _| Ok(()))
        .unwrap();
    let mut reverse = row();
    std::mem::swap(&mut reverse.before, &mut reverse.after);
    let mut saved = engine::Store::load(path.clone()).unwrap();
    saved
        .execute(
            "gaming",
            vec![reverse.clone()],
            false,
            Some(1),
            |_| Ok(vec![reverse.clone()]),
            |_, r| {
                assert_eq!(r.after, "0");
                Ok(())
            },
        )
        .unwrap();
    let raw = fs::read_to_string(&path)
        .unwrap()
        .replace("mock", "changed");
    fs::write(&path, raw).unwrap();
    assert!(engine::Store::load(path).is_err());
}
#[test]
fn reject_untrusted_rows() {
    let dir = tempfile::tempdir().unwrap();
    let mut s = engine::Store::load(dir.path().join("log")).unwrap();
    let mut fake = row();
    fake.after = ";cmd".into();
    for rows in [vec![], vec![row(), row()], vec![row(), fake]] {
        assert!(s
            .execute(
                "gaming",
                rows,
                false,
                None,
                |_| Ok(vec![row()]),
                |_, _| panic!()
            )
            .is_err());
    }
}
#[test]
fn recent_file_protected() {
    let d = tempfile::tempdir().unwrap();
    let p = d.path().join(if cfg!(windows) {
        "file.tmp"
    } else {
        "probe.12345678"
    });
    fs::write(&p, "test").unwrap();
    assert!(clean::candidate("tmp", &p).is_none());
}
#[test]
#[cfg(windows)]
fn windows_read_only() {
    assert_eq!(
        platform::platform(),
        "windows",
        "{:?}",
        System::kernel_version()
    );
    assert!(platform::inventory("gaming")
        .unwrap()
        .iter()
        .any(|r| r.id == "game"));
    assert!(platform::inventory("cmd").is_err());
}

#[test]
fn failure_stops_batch_and_is_recorded() {
    let dir = tempfile::tempdir().unwrap();
    let path = dir.path().join("log");
    let mut s = engine::Store::load(path.clone()).unwrap();
    let mut second = row();
    second.id = "visual".into();
    let batch = vec![row(), second];
    let result = s.execute(
        "mock",
        batch.clone(),
        false,
        None,
        |_| Ok(batch.clone()),
        |_, r| {
            assert_eq!(r.id, "game");
            anyhow::bail!("mock failure")
        },
    );
    assert!(result.is_err());
    let persisted = json!(engine::Store::load(path).unwrap());
    assert_eq!(persisted["records"][0]["status"], "error: mock failure");
    assert_eq!(persisted["records"][1]["status"], "skipped");
}
