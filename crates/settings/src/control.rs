/*
 * One running copy at a time, and a way to stop it from another terminal. Both
 * are files in the settings folder, so no port or socket is opened.
 */

use crate::config::folder;
use std::{
    fs::{self, File},
    path::Path,
    process::{Command, Stdio},
    time::{Duration, Instant},
};

pub struct Running {
    _lock: File,
}

fn lock_file(name: &str) -> Result<File, String> {
    fs::create_dir_all(folder()).map_err(|e| e.to_string())?;
    let path = folder().join(name);
    File::options().create(true).read(true).append(true).open(path).map_err(|e| e.to_string())
}

fn is_held(name: &str) -> bool {
    lock_file(name).is_ok_and(|file| file.try_lock().is_err())
}

/* Keeps a file locked for as long as the answer lives. None when another copy has it. */
pub fn hold(name: &str) -> Option<File> {
    lock_file(name).ok().filter(|file| file.try_lock().is_ok())
}

pub fn is_running() -> bool {
    is_held("running.lock")
}

impl Running {
    pub fn begin() -> Result<Self, String> {
        let lock = lock_file("running.lock")?;
        lock.try_lock().map_err(|_| "Slowlight is already running. `slowlight stop` ends it.".to_string())?;
        let _ = fs::remove_file(folder().join("stop"));
        Ok(Self { _lock: lock })
    }

    pub fn asked_to_stop() -> bool {
        asked("stop")
    }
}

/* A request is an empty file with a name. Whoever answers it takes it away. */
pub fn ask(name: &str) -> Result<(), String> {
    fs::write(folder().join(name), "").map_err(|e| e.to_string())
}

pub fn asked(name: &str) -> bool {
    let request = folder().join(name);
    request.exists() && fs::remove_file(request).is_ok()
}

pub fn stop() -> Result<(), String> {
    if !is_running() {
        return Err("Slowlight is not running.".into());
    }
    ask("stop")?;
    let begun = Instant::now();
    while is_running() {
        if begun.elapsed() > Duration::from_secs(8) {
            return Err("The running copy did not answer.".into());
        }
        std::thread::sleep(Duration::from_millis(100));
    }
    Ok(())
}

/* Starts `slowlight run` on its own, so that closing the terminal does not end it. */
pub fn start(program: &Path) -> Result<(), String> {
    if is_running() {
        return Err("Slowlight is already running.".into());
    }
    fs::create_dir_all(folder()).map_err(|e| e.to_string())?;
    let log = File::create(folder().join("last-run.log")).map_err(|e| e.to_string())?;
    let mut command = Command::new(program);
    command.arg("run").stdin(Stdio::null()).stdout(Stdio::null()).stderr(log);
    detach(&mut command);
    let mut child = command.spawn().map_err(|e| e.to_string())?;
    let begun = Instant::now();
    while begun.elapsed() < Duration::from_secs(3) {
        if child.try_wait().is_ok_and(|status| status.is_some()) {
            let log = fs::read_to_string(folder().join("last-run.log")).unwrap_or_default();
            return Err(format!("It ended at once:\n{}", log.trim()));
        }
        std::thread::sleep(Duration::from_millis(100));
    }
    Ok(())
}

/* Free of the terminal on macOS and Linux, and without a console window on Windows. */
#[cfg(unix)]
pub fn detach(command: &mut Command) {
    use std::os::unix::process::CommandExt;
    command.process_group(0);
}

#[cfg(windows)]
pub fn detach(command: &mut Command) {
    use std::os::windows::process::CommandExt;
    const CREATE_NO_WINDOW: u32 = 0x0800_0000;
    command.creation_flags(CREATE_NO_WINDOW);
}
