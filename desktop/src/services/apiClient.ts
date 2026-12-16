import type { SessionInfo, SystemHealth } from '../types/api';

const API_BASE = 'http://127.0.0.1:8742/api/v1';

export class AuthRequiredError extends Error {
  constructor(message = 'Desktop unlock required') {
    super(message);
    this.name = 'AuthRequiredError';
  }
}

class ApiClient {
  private token: string | null = null;
  private session: SessionInfo | null = null;
  private cachedLaunchToken: string | null =
    (import.meta.env?.VITE_PAI_LAUNCH_TOKEN as string | undefined) || null;
  private cachedPasscode: string | null = null;

  setManualCredentials(creds: { passcode?: string; launchToken?: string }) {
    if (creds.passcode) this.cachedPasscode = creds.passcode;
    if (creds.launchToken) this.cachedLaunchToken = creds.launchToken;
    this.token = null;
    this.session = null;
  }

  hasSession(): boolean {
    return Boolean(this.token && this.session);
  }

  private async resolveLaunchToken(): Promise<string | null> {
    if (this.cachedLaunchToken) return this.cachedLaunchToken;
    const isTauri = typeof window !== 'undefined' && '__TAURI_INTERNALS__' in window;
    if (isTauri) {
      try {
        const { invoke } = await import('@tauri-apps/api/core');
        const tok = await invoke<string>('get_desktop_launch_token');
        if (tok) {
          this.cachedLaunchToken = tok;
          return tok;
        }
      } catch {
        // Fallback to passcode prompt
      }
    }
    return null;
  }

  async ensureSession(): Promise<SessionInfo> {
    if (this.token && this.session) {
      return this.session;
    }
    const launchToken = await this.resolveLaunchToken();
    if (!launchToken && !this.cachedPasscode) {
      throw new AuthRequiredError(
        'Strict local authentication active. Enter your desktop passcode or launch token.'
      );
    }

    const resp = await fetch(`${API_BASE}/auth/desktop-session`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        user_id: 'usr-owner-01',
        organization_id: 'org-nova-commerce',
        launch_token: launchToken,
        passcode: this.cachedPasscode,
      }),
    });
    if (resp.status === 401) {
      this.cachedPasscode = null;
      throw new AuthRequiredError('Invalid passcode or launch token.');
    }
    if (!resp.ok) {
      const txt = await resp.text();
      throw new Error(`Authentication bootstrap failed: ${resp.status} ${txt}`);
    }
    const data = (await resp.json()) as SessionInfo;
    this.token = data.access_token;
    this.session = data;
    return data;
  }

  async request<T>(path: string, init?: RequestInit): Promise<T> {
    const sess = await this.ensureSession();
    const headers = new Headers(init?.headers);
    headers.set('Authorization', `Bearer ${sess.access_token}`);
    if (init?.body && !headers.has('Content-Type')) {
      headers.set('Content-Type', 'application/json');
    }
    const resp = await fetch(`${API_BASE}${path}`, { ...init, headers });
    if (resp.status === 401) {
      this.token = null;
      this.session = null;
      const refreshed = await this.ensureSession();
      headers.set('Authorization', `Bearer ${refreshed.access_token}`);
      const retry = await fetch(`${API_BASE}${path}`, { ...init, headers });
      if (!retry.ok) {
        throw new Error(await retry.text());
      }
      return (await retry.json()) as T;
    }
    if (!resp.ok) {
      const errText = await resp.text();
      throw new Error(errText || `HTTP ${resp.status}`);
    }
    return (await resp.json()) as T;
  }

  async getHealth(): Promise<SystemHealth> {
    const resp = await fetch(`${API_BASE}/health`);
    if (!resp.ok) {
      throw new Error(`Backend offline (${resp.status})`);
    }
    return (await resp.json()) as SystemHealth;
  }

  async getAuthStatus(): Promise<{
    strict_desktop_auth: boolean;
    passcode_configured: boolean;
    key_protection_mode: string;
  }> {
    const resp = await fetch(`${API_BASE}/auth/status`);
    if (!resp.ok) {
      throw new Error(`Auth status unavailable (${resp.status})`);
    }
    return resp.json();
  }

  async setupPasscode(body: {
    new_passcode: string;
    launch_token?: string | null;
    current_passcode?: string | null;
  }): Promise<{ passcode_configured: boolean }> {
    const launchToken = body.launch_token ?? (await this.resolveLaunchToken());
    const resp = await fetch(`${API_BASE}/auth/setup-passcode`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        new_passcode: body.new_passcode,
        launch_token: launchToken,
        current_passcode: body.current_passcode ?? null,
      }),
    });
    if (!resp.ok) {
      throw new Error(await resp.text());
    }
    return resp.json();
  }

  async invokeTauriBridge<T>(
    command: string,
    args?: Record<string, unknown>
  ): Promise<{ tauri: boolean; result?: T; fallbackReason?: string }> {
    const isTauri = typeof window !== 'undefined' && '__TAURI_INTERNALS__' in window;
    if (!isTauri) {
      return {
        tauri: false,
        fallbackReason: 'Running Vite UI preview without Tauri native shell; using backend scoped API.',
      };
    }
    const { invoke } = await import('@tauri-apps/api/core');
    const result = await invoke<T>(command, args);
    return { tauri: true, result };
  }
}

export const api = new ApiClient();
