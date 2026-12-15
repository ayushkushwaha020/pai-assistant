import type { SessionInfo, SystemHealth } from '../types/api';

const API_BASE = 'http://127.0.0.1:8742/api/v1';

class ApiClient {
  private token: string | null = null;
  private session: SessionInfo | null = null;

  async ensureSession(): Promise<SessionInfo> {
    if (this.token && this.session) {
      return this.session;
    }
    const resp = await fetch(`${API_BASE}/auth/desktop-session`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        user_id: 'usr-owner-01',
        organization_id: 'org-nova-commerce',
      }),
    });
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

  async invokeTauriBridge<T>(command: string, args?: Record<string, unknown>): Promise<{ tauri: boolean; result?: T; fallbackReason?: string }> {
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
