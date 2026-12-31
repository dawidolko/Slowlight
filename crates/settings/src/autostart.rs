/*
 * Start with the session, in the way each system expects, and only when asked.
 * There is one entry: the program that asked last is the one that starts.
 */

#[cfg(not(windows))]
mod place {
    use std::{
        env, fs,
        path::{Path, PathBuf},
    };

    fn home() -> PathBuf {
        env::var_os("HOME").unwrap_or_else(|| ".".into()).into()
    }

    #[cfg(target_os = "macos")]
    fn file() -> PathBuf {
        home().join("Library/LaunchAgents/pl.dawidolko.slowlight.plist")
    }

    #[cfg(target_os = "macos")]
    fn text(program: &str, word: &str) -> String {
        let program = program.replace('&', "&amp;").replace('<', "&lt;");
        format!(
            "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<!DOCTYPE plist PUBLIC \"-//Apple//DTD PLIST 1.0//EN\" \
             \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">\n<plist version=\"1.0\">\n<dict>\n  \
             <key>Label</key><string>pl.dawidolko.slowlight</string>\n  <key>ProgramArguments</key>\n  \
             <array><string>{program}</string><string>{word}</string></array>\n  <key>RunAtLoad</key><true/>\n  \
             <key>ProcessType</key><string>Background</string>\n  \
             <key>LimitLoadToSessionType</key><string>Aqua</string>\n</dict>\n</plist>\n"
        )
    }

    #[cfg(not(target_os = "macos"))]
    fn file() -> PathBuf {
        env::var_os("XDG_CONFIG_HOME")
            .map_or_else(|| home().join(".config"), PathBuf::from)
            .join("autostart/slowlight.desktop")
    }

    #[cfg(not(target_os = "macos"))]
    fn text(program: &str, word: &str) -> String {
        format!(
            "[Desktop Entry]\nType=Application\nName=Slowlight\nComment=Animated wallpaper\n\
             Exec=\"{program}\" {word}\nNoDisplay=true\n"
        )
    }

    pub fn on(program: &Path, word: &str) -> Result<String, String> {
        let path = file();
        fs::create_dir_all(path.parent().expect("a folder")).map_err(|e| e.to_string())?;
        fs::write(&path, text(&program.to_string_lossy(), word)).map_err(|e| e.to_string())?;
        Ok(path.display().to_string())
    }

    pub fn off() -> Result<(), String> {
        match fs::remove_file(file()) {
            Err(e) if e.kind() != std::io::ErrorKind::NotFound => Err(e.to_string()),
            _ => Ok(()),
        }
    }

    pub fn is_on() -> bool {
        file().exists()
    }
}

#[cfg(windows)]
mod place {
    use std::{path::Path, ptr::null_mut};
    use windows_sys::{
        Win32::System::Registry::{
            HKEY_CURRENT_USER, REG_SZ, RRF_RT_REG_SZ, RegDeleteKeyValueW, RegGetValueW, RegSetKeyValueW,
        },
        core::w,
    };

    const KEY: *const u16 = w!("Software\\Microsoft\\Windows\\CurrentVersion\\Run");
    const NAME: *const u16 = w!("Slowlight");

    /* conhost --headless keeps a console window from opening at sign-in. */
    pub fn on(program: &Path, word: &str) -> Result<String, String> {
        let command = format!("conhost.exe --headless \"{}\" {word}", program.display());
        let wide: Vec<u16> = command.encode_utf16().chain([0]).collect();
        let bytes = (wide.len() * 2) as u32;
        let code = unsafe { RegSetKeyValueW(HKEY_CURRENT_USER, KEY, NAME, REG_SZ, wide.as_ptr().cast(), bytes) };
        if code != 0 {
            return Err(format!("The registry answered with error {code}."));
        }
        Ok("HKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Run".into())
    }

    pub fn off() -> Result<(), String> {
        unsafe { RegDeleteKeyValueW(HKEY_CURRENT_USER, KEY, NAME) };
        Ok(())
    }

    pub fn is_on() -> bool {
        unsafe { RegGetValueW(HKEY_CURRENT_USER, KEY, NAME, RRF_RT_REG_SZ, null_mut(), null_mut(), null_mut()) == 0 }
    }
}

pub use place::{is_on, off, on};
