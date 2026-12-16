use serde::Serialize;
use sha2::{Digest, Sha256};
use std::fs;
use std::path::{Path, PathBuf};
use std::sync::Mutex;
use tauri::State;

#[derive(Debug, Clone, Serialize)]
pub struct NativeAuditEntry {
    pub command: String,
    pub target: String,
    pub outcome: String,
    pub detail: String,
}

pub struct BridgeState {
    pub allowed_roots: Mutex<Vec<PathBuf>>,
    pub audit_log: Mutex<Vec<NativeAuditEntry>>,
    pub operating_mode: Mutex<String>,
}

impl BridgeState {
    fn new() -> Self {
        let default_root = PathBuf::from(r"F:\anti gravity\pai-assistant\synthetic_data");
        Self {
            allowed_roots: Mutex::new(vec![default_root]),
            audit_log: Mutex::new(Vec::new()),
            operating_mode: Mutex::new("CONTROLLED_AUTOMATION".to_string()),
        }
    }

    fn record(&self, command: &str, target: &str, outcome: &str, detail: &str) {
        if let Ok(mut log) = self.audit_log.lock() {
            log.push(NativeAuditEntry {
                command: command.to_string(),
                target: target.to_string(),
                outcome: outcome.to_string(),
                detail: detail.to_string(),
            });
            if log.len() > 200 {
                let overflow = log.len() - 200;
                log.drain(0..overflow);
            }
        }
    }

    fn is_path_permitted(&self, candidate: &Path) -> Result<PathBuf, String> {
        let canonical = fs::canonicalize(candidate)
            .map_err(|e| format!("Path does not exist or cannot be resolved: {e}"))?;
        let roots = self
            .allowed_roots
            .lock()
            .map_err(|_| "Bridge root lock poisoned".to_string())?;
        for root in roots.iter() {
            if let Ok(canon_root) = fs::canonicalize(root) {
                if canonical.starts_with(&canon_root) {
                    return Ok(canonical);
                }
            }
        }
        Err(format!(
            "Native Bridge Policy Denial: '{}' is outside explicitly permitted user folders.",
            canonical.display()
        ))
    }
}

#[derive(Serialize)]
pub struct BridgeStatus {
    pub product: String,
    pub native_bridge_active: bool,
    pub operating_mode: String,
    pub allowed_roots: Vec<String>,
    pub arbitrary_shell_enabled: bool,
    pub audit_count: usize,
}

#[derive(Serialize)]
pub struct ScopedFilePreview {
    pub path: String,
    pub sha256: String,
    pub size_bytes: usize,
    pub content_preview: String,
}

#[tauri::command]
fn get_bridge_status(state: State<'_, BridgeState>) -> BridgeStatus {
    let mode = state
        .operating_mode
        .lock()
        .map(|m| m.clone())
        .unwrap_or_else(|_| "UNKNOWN".to_string());
    let roots = state
        .allowed_roots
        .lock()
        .map(|r| r.iter().map(|p| p.display().to_string()).collect())
        .unwrap_or_default();
    let count = state.audit_log.lock().map(|l| l.len()).unwrap_or(0);

    BridgeStatus {
        product: "PAI ASSISTANT".to_string(),
        native_bridge_active: true,
        operating_mode: mode,
        allowed_roots: roots,
        arbitrary_shell_enabled: false,
        audit_count: count,
    }
}

#[tauri::command]
fn set_bridge_operating_mode(mode: String, state: State<'_, BridgeState>) -> Result<String, String> {
    let allowed = [
        "NORMAL",
        "LOCAL_PRIVACY",
        "READ_ONLY",
        "CONTROLLED_AUTOMATION",
        "DEVELOPER",
        "MAINTENANCE",
    ];
    if !allowed.contains(&mode.as_str()) {
        state.record("set_bridge_operating_mode", &mode, "DENIED", "Unsupported operating mode");
        return Err(format!("Unsupported mode: {mode}"));
    }
    if let Ok(mut guard) = state.operating_mode.lock() {
        *guard = mode.clone();
    }
    state.record("set_bridge_operating_mode", &mode, "ALLOWED", "Mode updated");
    Ok(mode)
}

#[tauri::command]
fn read_user_selected_file(path: String, state: State<'_, BridgeState>) -> Result<ScopedFilePreview, String> {
    let candidate = PathBuf::from(&path);
    let safe_path = match state.is_path_permitted(&candidate) {
        Ok(p) => p,
        Err(err) => {
            state.record("read_user_selected_file", &path, "BLOCKED", &err);
            return Err(err);
        }
    };

    let bytes = fs::read(&safe_path).map_err(|e| format!("Failed to read file: {e}"))?;
    let mut hasher = Sha256::new();
    hasher.update(&bytes);
    let digest = hex::encode(hasher.finalize());
    let text = String::from_utf8_lossy(&bytes);
    let preview: String = text.chars().take(4096).collect();

    state.record(
        "read_user_selected_file",
        &safe_path.display().to_string(),
        "ALLOWED",
        &format!("Read {} bytes (sha256={})", bytes.len(), &digest[..12]),
    );

    Ok(ScopedFilePreview {
        path: safe_path.display().to_string(),
        sha256: digest,
        size_bytes: bytes.len(),
        content_preview: preview,
    })
}

#[tauri::command]
fn list_permitted_workspace_files(state: State<'_, BridgeState>) -> Result<Vec<String>, String> {
    let roots = state
        .allowed_roots
        .lock()
        .map_err(|_| "Lock error".to_string())?
        .clone();
    let mut files = Vec::new();
    for root in roots {
        if let Ok(entries) = fs::read_dir(&root) {
            for entry in entries.flatten() {
                files.push(entry.path().display().to_string());
            }
        }
    }
    state.record(
        "list_permitted_workspace_files",
        "allowed_roots",
        "ALLOWED",
        &format!("Listed {} top-level entries", files.len()),
    );
    Ok(files)
}

#[cfg(windows)]
fn dpapi_unprotect_hex(raw: &[u8]) -> Result<String, String> {
    if !raw.starts_with(b"DPAPI:hex:") {
        return Ok(String::from_utf8_lossy(raw).trim().to_string());
    }
    let hex_part = std::str::from_utf8(&raw[10..])
        .map_err(|e| format!("Invalid UTF-8 in sealed token: {e}"))?
        .trim();
    let cipher = hex::decode(hex_part).map_err(|e| format!("Invalid hex in sealed token: {e}"))?;

    #[repr(C)]
    struct DataBlob {
        cb_data: u32,
        pb_data: *mut u8,
    }

    #[link(name = "crypt32")]
    extern "system" {
        fn CryptUnprotectData(
            p_data_in: *const DataBlob,
            ppsz_data_descr: *mut *mut u16,
            p_optional_entropy: *const DataBlob,
            pv_reserved: *mut core::ffi::c_void,
            p_prompt_struct: *mut core::ffi::c_void,
            dw_flags: u32,
            p_data_out: *mut DataBlob,
        ) -> i32;
    }

    #[link(name = "kernel32")]
    extern "system" {
        fn LocalFree(h_mem: *mut core::ffi::c_void) -> *mut core::ffi::c_void;
    }

    let entropy = b"PAI-ASSISTANT-V2";
    let in_blob = DataBlob {
        cb_data: cipher.len() as u32,
        pb_data: cipher.as_ptr() as *mut u8,
    };
    let ent_blob = DataBlob {
        cb_data: entropy.len() as u32,
        pb_data: entropy.as_ptr() as *mut u8,
    };
    let mut out_blob = DataBlob {
        cb_data: 0,
        pb_data: std::ptr::null_mut(),
    };

    let ok = unsafe {
        CryptUnprotectData(
            &in_blob,
            std::ptr::null_mut(),
            &ent_blob,
            std::ptr::null_mut(),
            std::ptr::null_mut(),
            0x1,
            &mut out_blob,
        )
    };
    if ok == 0 {
        return Err("Windows DPAPI CryptUnprotectData failed".to_string());
    }
    let plain = unsafe {
        let slice = std::slice::from_raw_parts(out_blob.pb_data, out_blob.cb_data as usize);
        let text = String::from_utf8_lossy(slice).trim().to_string();
        LocalFree(out_blob.pb_data as *mut core::ffi::c_void);
        text
    };
    Ok(plain)
}

#[cfg(not(windows))]
fn dpapi_unprotect_hex(raw: &[u8]) -> Result<String, String> {
    Ok(String::from_utf8_lossy(raw).trim().to_string())
}

#[tauri::command]
fn get_desktop_launch_token(state: State<'_, BridgeState>) -> Result<String, String> {
    let token_path = PathBuf::from(r"F:\anti gravity\pai-assistant\data\keys\desktop_launch.token");
    let raw = fs::read(&token_path)
        .map_err(|e| format!("Desktop launch token unavailable ({}): {e}", token_path.display()))?;
    let token = dpapi_unprotect_hex(&raw)?;
    state.record(
        "get_desktop_launch_token",
        "data/keys/desktop_launch.token",
        "ALLOWED",
        "Unsealed desktop launch token for local session handshake",
    );
    Ok(token)
}

#[tauri::command]
fn get_system_bridge_audit_log(state: State<'_, BridgeState>) -> Vec<NativeAuditEntry> {
    state
        .audit_log
        .lock()
        .map(|l| l.clone())
        .unwrap_or_default()
}

#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
    tauri::Builder::default()
        .manage(BridgeState::new())
        .invoke_handler(tauri::generate_handler![
            get_bridge_status,
            set_bridge_operating_mode,
            read_user_selected_file,
            list_permitted_workspace_files,
            get_desktop_launch_token,
            get_system_bridge_audit_log
        ])
        .run(tauri::generate_context!())
        .expect("error while running PAI ASSISTANT Tauri shell");
}
