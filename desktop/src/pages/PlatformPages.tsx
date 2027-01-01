import { useEffect, useState } from 'react';
import { Cloud, Download, QrCode, RefreshCw, ShieldOff, Terminal, Upload } from 'lucide-react';
import { api } from '../services/apiClient';
import { Badge } from '../components/Badge';
import type { OperatingMode, SystemHealth } from '../types/api';

export function IntegrationsPage() {
  const [integrations, setIntegrations] = useState<
    {
      id: string;
      provider: string;
      display_name: string;
      mode: string;
      status: string;
      requires_internet_for_live: boolean;
      has_encrypted_credential: boolean;
      scopes: { scope: string; access_mode: string; granted: boolean }[];
    }[]
  >([]);
  const [ghStatus, setGhStatus] = useState<{
    connected: boolean;
    connection: {
      github_username: string;
      has_token: boolean;
      token_preview: string;
      repo_count: number;
      public_repo_count: number;
      private_repo_count: number;
      total_open_issues: number;
      total_open_prs: number;
      failing_ci_count: number;
      security_findings_count: number;
      last_synced_at_iso: string;
    } | null;
    repos: {
      full_name: string;
      is_private: boolean;
      default_branch: string;
      primary_language: string;
      open_issues_count: number;
      open_prs_count: number;
      latest_ci_status: string;
      latest_commit_sha: string;
      latest_commit_message: string;
      security_score: number;
      security_summary: string;
    }[];
  } | null>(null);
  const [ghUser, setGhUser] = useState('');
  const [ghPat, setGhPat] = useState('');
  const [ghMsg, setGhMsg] = useState<string | null>(null);
  const [ghBusy, setGhBusy] = useState(false);

  const [oauthState, setOauthState] = useState<{
    github_oauth_configured: boolean;
    github_callback_url: string;
    google_oauth_configured: boolean;
    google_callback_url: string;
    gh_cli: { available: boolean; logged_in: boolean; account: string | null };
    google: { connected: boolean; email: string | null; scopes: string[] };
  } | null>(null);
  const [showOAuthSetup, setShowOAuthSetup] = useState(false);
  const [ghClientId, setGhClientId] = useState('');
  const [ghClientSecret, setGhClientSecret] = useState('');
  const [googleClientId, setGoogleClientId] = useState('');
  const [googleClientSecret, setGoogleClientSecret] = useState('');
  const [googleLiveData, setGoogleLiveData] = useState<{
    gmail_messages_count: number;
    drive_files: { id: string; name: string; mimeType: string }[];
    calendar_events: { summary?: string; start?: string }[];
  } | null>(null);
  const [oauthMsg, setOauthMsg] = useState<string | null>(null);

  async function loadAll() {
    const [ws, gh, oa] = await Promise.all([
      api.request<{ integrations: typeof integrations }>('/workspace/overview'),
      api.request<typeof ghStatus>('/integrations/github/status'),
      api.request<typeof oauthState>('/integrations/oauth/config'),
    ]);
    setIntegrations(ws.integrations);
    setGhStatus(gh);
    setOauthState(oa);
    if (gh?.connection?.github_username && !ghUser) {
      setGhUser(gh.connection.github_username);
    }
  }

  useEffect(() => {
    loadAll();
  }, []);

  async function handleConnectGhCli() {
    setGhBusy(true);
    setGhMsg(null);
    try {
      const res = await api.request<typeof ghStatus>('/integrations/github/connect-gh-cli', {
        method: 'POST',
      });
      setGhStatus(res);
      await loadAll();
      setGhMsg(
        `Signed in via local GitHub CLI (@${res?.connection?.github_username}) — synced ${res?.connection?.repo_count ?? 0} repositories.`
      );
    } catch (err) {
      setGhMsg(err instanceof Error ? err.message : 'GitHub CLI sign-in failed.');
    } finally {
      setGhBusy(false);
    }
  }

  async function handleOAuthLogin(provider: 'github' | 'google') {
    setOauthMsg(null);
    try {
      const res = await api.request<{ auth_url: string }>(
        `/integrations/oauth/${provider}/start`
      );
      window.open(res.auth_url, '_blank', 'noopener');
      setOauthMsg(
        `Opened ${provider.toUpperCase()} login in a new tab. Complete consent there, then return and click Sync.`
      );
    } catch (err) {
      setOauthMsg(err instanceof Error ? err.message : `${provider} OAuth failed.`);
      setShowOAuthSetup(true);
    }
  }

  async function handleSaveOAuthConfig() {
    setOauthMsg(null);
    try {
      const updated = await api.request<typeof oauthState>('/integrations/oauth/config', {
        method: 'POST',
        body: JSON.stringify({
          github_client_id: ghClientId || null,
          github_client_secret: ghClientSecret || null,
          google_client_id: googleClientId || null,
          google_client_secret: googleClientSecret || null,
        }),
      });
      setOauthState(updated);
      setGhClientSecret('');
      setGoogleClientSecret('');
      setOauthMsg('Saved OAuth Client ID/Secret securely via Windows DPAPI.');
    } catch (err) {
      setOauthMsg(err instanceof Error ? err.message : 'Failed saving OAuth config.');
    }
  }

  async function handleGoogleSync() {
    setOauthMsg(null);
    try {
      const data = await api.request<typeof googleLiveData>('/integrations/google/sync', {
        method: 'POST',
      });
      setGoogleLiveData(data);
      setOauthMsg('Synced live Gmail, Google Drive & Calendar items.');
    } catch (err) {
      setOauthMsg(err instanceof Error ? err.message : 'Google sync failed.');
    }
  }

  async function handleGoogleDisconnect() {
    await api.request('/integrations/google', { method: 'DELETE' });
    setGoogleLiveData(null);
    await loadAll();
    setOauthMsg('Disconnected Google OAuth.');
  }

  async function handleGitHubConnect() {
    setGhBusy(true);
    setGhMsg(null);
    try {
      const res = await api.request<typeof ghStatus>('/integrations/github/connect', {
        method: 'POST',
        body: JSON.stringify({
          github_username: ghUser,
          personal_access_token: ghPat || null,
        }),
      });
      setGhPat('');
      setGhStatus(res);
      await loadAll();
      setGhMsg(`Synced ${res?.connection?.repo_count ?? 0} real repositories.`);
    } catch (err) {
      setGhMsg(err instanceof Error ? err.message : 'GitHub connection failed.');
    } finally {
      setGhBusy(false);
    }
  }

  async function handleGitHubRescan() {
    setGhBusy(true);
    setGhMsg(null);
    try {
      const res = await api.request<typeof ghStatus>('/integrations/github/sync', { method: 'POST' });
      setGhStatus(res);
      await loadAll();
      setGhMsg(`Rescanned ${res?.connection?.repo_count ?? 0} repositories.`);
    } catch (err) {
      setGhMsg(err instanceof Error ? err.message : 'Rescan failed.');
    } finally {
      setGhBusy(false);
    }
  }

  async function handleGitHubDisconnect() {
    setGhBusy(true);
    try {
      await api.request('/integrations/github', { method: 'DELETE' });
      setGhPat('');
      await loadAll();
      setGhMsg('Disconnected GitHub and cleared cached tokens.');
    } finally {
      setGhBusy(false);
    }
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold text-slate-100">Integrations &amp; Scopes</h1>
        <p className="mt-1 text-sm text-slate-400">
          Least-privilege OAuth, real GitHub repository telemetry, and local DPAPI-encrypted credentials (never returned to the frontend).
        </p>
      </div>

      <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5 text-xs">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div>
            <h2 className="text-base font-semibold text-slate-100">One-Click Account Logins (GitHub &amp; Google Services)</h2>
            <p className="mt-1 text-slate-400">
              Sign in directly with OAuth 2.0 (or local GitHub CLI session) instead of manually pasting PAT tokens.
            </p>
          </div>
          <button
            type="button"
            onClick={() => setShowOAuthSetup((v) => !v)}
            className="rounded-lg border border-slate-700 px-3 py-1.5 text-xs text-slate-300 hover:bg-slate-800"
          >
            {showOAuthSetup ? 'Hide OAuth App Setup' : 'OAuth App Setup (Client IDs)'}
          </button>
        </div>

        <div className="mt-4 grid grid-cols-1 gap-3 md:grid-cols-2">
          <div className="rounded-lg border border-slate-800 bg-slate-950/60 p-4">
            <div className="flex items-center justify-between">
              <span className="font-semibold text-slate-100">GitHub Account</span>
              <Badge tone={ghStatus?.connected ? 'green' : 'amber'}>
                {ghStatus?.connected ? `@${ghStatus.connection?.github_username}` : 'Signed Out'}
              </Badge>
            </div>
            <p className="mt-1 text-slate-400">
              Scopes: repos, commits, PRs, Actions CI &amp; security alerts.
            </p>
            <div className="mt-3 flex flex-wrap gap-2">
              {oauthState?.gh_cli.logged_in ? (
                <button
                  type="button"
                  disabled={ghBusy}
                  onClick={handleConnectGhCli}
                  className="rounded-lg bg-emerald-600 px-3 py-2 font-semibold text-white hover:bg-emerald-500 disabled:opacity-50"
                >
                  {ghBusy ? 'Syncing...' : `Login via GitHub CLI (@${oauthState.gh_cli.account ?? 'local'})`}
                </button>
              ) : null}
              <button
                type="button"
                onClick={() => handleOAuthLogin('github')}
                className="rounded-lg border border-blue-500/40 bg-blue-600/20 px-3 py-2 font-semibold text-blue-200 hover:bg-blue-600/30"
              >
                Sign in with GitHub (OAuth)
              </button>
            </div>
          </div>

          <div className="rounded-lg border border-slate-800 bg-slate-950/60 p-4">
            <div className="flex items-center justify-between">
              <span className="font-semibold text-slate-100">Google Account (All Services)</span>
              <Badge tone={oauthState?.google.connected ? 'green' : 'amber'}>
                {oauthState?.google.connected ? oauthState.google.email ?? 'Connected' : 'Not Connected'}
              </Badge>
            </div>
            <p className="mt-1 text-slate-400">
              PKCE Scopes: Gmail, Drive, Docs, Sheets &amp; Calendar.
            </p>
            <div className="mt-3 flex flex-wrap gap-2">
              <button
                type="button"
                onClick={() => handleOAuthLogin('google')}
                className="rounded-lg bg-blue-600 px-3 py-2 font-semibold text-white hover:bg-blue-500"
              >
                Sign in with Google (OAuth PKCE)
              </button>
              {oauthState?.google.connected ? (
                <>
                  <button
                    type="button"
                    onClick={handleGoogleSync}
                    className="rounded-lg border border-emerald-500/40 px-3 py-2 text-emerald-300 hover:bg-emerald-500/15"
                  >
                    Sync Real Data
                  </button>
                  <button
                    type="button"
                    onClick={handleGoogleDisconnect}
                    className="rounded-lg border border-rose-500/40 px-3 py-2 text-rose-300 hover:bg-rose-500/15"
                  >
                    Disconnect
                  </button>
                </>
              ) : null}
            </div>
          </div>
        </div>

        {oauthMsg ? <p className="mt-3 text-blue-300">{oauthMsg}</p> : null}

        {googleLiveData ? (
          <div className="mt-3 rounded-lg border border-emerald-500/30 bg-emerald-500/10 p-3">
            <div className="font-semibold text-emerald-200">
              Live Google Workspace: {googleLiveData.gmail_messages_count} Gmail messages • {googleLiveData.drive_files.length} Drive files • {googleLiveData.calendar_events.length} Calendar events
            </div>
          </div>
        ) : null}

        {showOAuthSetup ? (
          <div className="mt-4 space-y-3 rounded-lg border border-slate-700 bg-slate-950/80 p-4">
            <div className="text-slate-300">
              Paste your own OAuth App credentials (sealed locally with Windows DPAPI, never exposed back):
              <div className="mt-1 font-mono text-[11px] text-slate-400">
                GitHub Callback: {oauthState?.github_callback_url} <br />
                Google Callback: {oauthState?.google_callback_url}
              </div>
            </div>
            <div className="grid grid-cols-1 gap-2 md:grid-cols-2">
              <input
                placeholder={`GitHub Client ID ${oauthState?.github_oauth_configured ? '(configured)' : ''}`}
                value={ghClientId}
                onChange={(e) => setGhClientId(e.target.value)}
                className="rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-xs text-slate-100"
              />
              <input
                type="password"
                placeholder="GitHub Client Secret"
                value={ghClientSecret}
                onChange={(e) => setGhClientSecret(e.target.value)}
                className="rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-xs text-slate-100"
              />
              <input
                placeholder={`Google Client ID ${oauthState?.google_oauth_configured ? '(configured)' : ''}`}
                value={googleClientId}
                onChange={(e) => setGoogleClientId(e.target.value)}
                className="rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-xs text-slate-100"
              />
              <input
                type="password"
                placeholder="Google Client Secret"
                value={googleClientSecret}
                onChange={(e) => setGoogleClientSecret(e.target.value)}
                className="rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-xs text-slate-100"
              />
            </div>
            <button
              type="button"
              onClick={handleSaveOAuthConfig}
              className="rounded-lg bg-violet-600 px-4 py-2 font-semibold text-white hover:bg-violet-500"
            >
              Save OAuth Credentials (DPAPI)
            </button>
          </div>
        ) : null}
      </section>

      <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5 text-xs">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div>
            <h2 className="text-base font-semibold text-slate-100">GitHub Repositories &amp; Security Audit</h2>
            <p className="mt-1 text-slate-400">
              Connect your GitHub username (public repos) or Personal Access Token (private repos, Dependabot, secret scanning, branch protection).
            </p>
          </div>
          {ghStatus?.connected && ghStatus.connection ? (
            <Badge tone="green">
              @{ghStatus.connection.github_username} ({ghStatus.connection.repo_count} repos)
            </Badge>
          ) : (
            <Badge tone="amber">Not Connected</Badge>
          )}
        </div>

        <div className="mt-4 flex flex-wrap gap-2">
          <input
            aria-label="GitHub Username"
            placeholder="GitHub username (e.g. ayushkushwaha020)"
            value={ghUser}
            onChange={(e) => setGhUser(e.target.value)}
            className="min-w-52 flex-1 rounded-lg border border-slate-700 bg-slate-950 px-3 py-2 text-xs text-slate-100"
          />
          <input
            aria-label="GitHub Personal Access Token"
            type="password"
            placeholder={
              ghStatus?.connection?.has_token
                ? `Saved in DPAPI (${ghStatus.connection.token_preview})`
                : 'Optional PAT (ghp_... / github_pat_...)'
            }
            value={ghPat}
            onChange={(e) => setGhPat(e.target.value)}
            className="min-w-60 flex-1 rounded-lg border border-slate-700 bg-slate-950 px-3 py-2 text-xs text-slate-100"
          />
          <button
            type="button"
            disabled={ghBusy}
            onClick={handleGitHubConnect}
            className="rounded-lg bg-blue-600 px-3 py-2 font-semibold text-white hover:bg-blue-500 disabled:opacity-50"
          >
            {ghBusy ? 'Scanning...' : 'Connect & Scan'}
          </button>
          {ghStatus?.connected ? (
            <>
              <button
                type="button"
                disabled={ghBusy}
                onClick={handleGitHubRescan}
                className="rounded-lg border border-slate-700 px-3 py-2 text-slate-200 hover:bg-slate-800"
              >
                Rescan
              </button>
              <button
                type="button"
                disabled={ghBusy}
                onClick={handleGitHubDisconnect}
                className="rounded-lg border border-rose-500/40 px-3 py-2 text-rose-300 hover:bg-rose-500/15"
              >
                Disconnect
              </button>
            </>
          ) : null}
        </div>
        {ghMsg ? <p className="mt-2 text-emerald-300">{ghMsg}</p> : null}

        {ghStatus?.repos && ghStatus.repos.length > 0 ? (
          <div className="mt-4 space-y-2">
            {ghStatus.repos.map((r) => (
              <div key={r.full_name} className="rounded-lg border border-slate-800 bg-slate-950/60 p-3">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <span className="font-semibold text-slate-100">{r.full_name}</span>
                  <div className="flex items-center gap-2">
                    <Badge tone={r.latest_ci_status === 'FAILURE' ? 'red' : 'blue'}>
                      CI: {r.latest_ci_status}
                    </Badge>
                    <Badge tone={r.security_score >= 85 ? 'green' : r.security_score >= 65 ? 'amber' : 'red'}>
                      Score {r.security_score}/100
                    </Badge>
                  </div>
                </div>
                <div className="mt-1 text-slate-400">
                  {r.is_private ? 'Private' : 'Public'} &bull; {r.primary_language} &bull; {r.default_branch} &bull; PRs: {r.open_prs_count} &bull; Issues: {r.open_issues_count}
                </div>
                <div className="mt-1 text-slate-300">
                  Latest ({r.latest_commit_sha || 'n/a'}): {r.latest_commit_message}
                </div>
                <div className="mt-1 text-amber-300">Security: {r.security_summary}</div>
              </div>
            ))}
          </div>
        ) : null}
      </section>

      <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
        {integrations.map((intg) => (
          <article key={intg.id} className="rounded-xl border border-slate-800 bg-[#0d1424] p-5 text-xs">
            <div className="flex items-center justify-between gap-2">
              <h2 className="text-sm font-semibold text-slate-100">{intg.display_name}</h2>
              <Badge>{intg.status}</Badge>
            </div>
            <div className="mt-1 text-slate-400">
              Mode: {intg.mode} &bull; Live API Internet Required: {String(intg.requires_internet_for_live)} &bull; Encrypted Vault:{' '}
              {intg.has_encrypted_credential ? 'Active' : 'None'}
            </div>
            <div className="mt-3 flex flex-wrap gap-1.5">
              {intg.scopes.map((sc) => (
                <Badge key={sc.scope} tone="blue">
                  {sc.scope} ({sc.access_mode})
                </Badge>
              ))}
            </div>
          </article>
        ))}
      </div>
    </div>
  );
}

export function DevicesPage() {
  const [devices, setDevices] = useState<
    { id: string; device_name: string; platform: string; connection_mode: string; status: string; last_sync_at: string | null; scopes: string[] }[]
  >([]);
  const [pairing, setPairing] = useState<{
    pairing_code: string;
    nonce: string;
    expires_at: string;
    qr_svg_data_uri: string;
    qr_payload: Record<string, unknown>;
  } | null>(null);
  const [syncInfo, setSyncInfo] = useState<{ recent_syncs: { id: string; payload_summary: string; synced_at: string }[] } | null>(null);
  const [spConfig, setSpConfig] = useState<{
    serverpod_url: string;
    is_loopback: boolean;
    allow_cloud_relay: boolean;
    relay_secret_preview: string;
    relay_secret?: string;
  } | null>(null);
  const [spUrlInput, setSpUrlInput] = useState('');
  const [spStatusMsg, setSpStatusMsg] = useState<string | null>(null);

  async function load() {
    const [d, s, sp] = await Promise.all([
      api.request<typeof devices>('/devices'),
      api.request<typeof syncInfo>('/sync/status'),
      api.request<typeof spConfig>('/sync/serverpod/config'),
    ]);
    setDevices(d);
    setSyncInfo(s);
    setSpConfig(sp);
    if (sp && !spUrlInput) setSpUrlInput(sp.serverpod_url);
  }

  useEffect(() => {
    load();
  }, []);

  async function generateQr() {
    const res = await api.request<typeof pairing>('/devices/pair/init', { method: 'POST' });
    setPairing(res);
  }

  async function revoke(id: string) {
    await api.request('/devices/revoke', { method: 'POST', body: JSON.stringify({ device_id: id }) });
    await load();
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-semibold text-slate-100">Device Synchronization Gateway</h1>
          <p className="mt-1 text-sm text-slate-400">
            QR pairing for PAI MOBILE companion over local LAN / VPN with short-lived tokens, replay protection, and instant revocation.
          </p>
        </div>
        <button
          type="button"
          onClick={generateQr}
          className="inline-flex items-center gap-2 rounded-lg bg-blue-600 px-4 py-2 text-xs font-semibold text-white hover:bg-blue-500"
        >
          <QrCode size={15} /> Generate Pairing QR
        </button>
      </div>

      {pairing ? (
        <section className="flex flex-wrap items-center gap-6 rounded-xl border border-blue-500/40 bg-[#0d1424] p-5">
          <img
            src={pairing.qr_svg_data_uri}
            alt={`Device pairing QR code ${pairing.pairing_code}`}
            className="h-44 w-44 rounded-lg bg-white p-2"
          />
          <div className="space-y-2 text-xs">
            <div className="text-base font-semibold text-slate-100">
              Pairing Code: <code className="text-blue-300">{pairing.pairing_code}</code>
            </div>
            <p className="text-slate-400">Nonce: <code>{pairing.nonce}</code></p>
            <p className="text-slate-400">Expires: {new Date(pairing.expires_at).toLocaleString()}</p>
            <p className="text-emerald-300">
              Mobile receives scoped permissions only — never unrestricted desktop execution.
            </p>
          </div>
        </section>
      ) : null}

      <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5">
        <h2 className="mb-3 text-base font-semibold text-slate-100">Paired Mobile Companions</h2>
        {devices.length === 0 ? (
          <p className="text-xs text-slate-400">No mobile companions paired yet. Click Generate Pairing QR to link a device.</p>
        ) : (
          <div className="space-y-3">
            {devices.map((d) => (
              <div key={d.id} className="flex flex-wrap items-center justify-between gap-3 rounded-lg border border-slate-800 bg-slate-950/60 p-4 text-xs">
                <div>
                  <div className="flex items-center gap-2">
                    <span className="font-semibold text-slate-100">{d.device_name}</span>
                    <Badge>{d.status}</Badge>
                    <Badge tone="blue">{d.connection_mode}</Badge>
                  </div>
                  <div className="mt-1 text-slate-400">
                    Platform: {d.platform} &bull; Scopes: {d.scopes.join(', ')}
                  </div>
                </div>
                {d.status === 'ACTIVE' ? (
                  <button
                    type="button"
                    onClick={() => revoke(d.id)}
                    className="inline-flex items-center gap-1 rounded-lg border border-rose-500/40 px-3 py-1.5 text-xs text-rose-300 hover:bg-rose-500/15"
                  >
                    <ShieldOff size={14} /> Revoke Access
                  </button>
                ) : null}
              </div>
            ))}
          </div>
        )}
      </section>

      <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div>
            <h2 className="flex items-center gap-2 text-base font-semibold text-slate-100">
              <Cloud size={16} className="text-violet-400" /> Serverpod Cloud &amp; Mobile Relay
            </h2>
            <p className="mt-1 text-xs text-slate-400">
              Sync sanitized governance snapshots, pending approvals, and EffectProof receipts to your Serverpod backend (local or Serverpod Cloud).
            </p>
          </div>
          {spConfig ? (
            <Badge tone={spConfig.is_loopback ? 'green' : spConfig.allow_cloud_relay ? 'violet' : 'amber'}>
              {spConfig.is_loopback ? 'Loopback Relay' : spConfig.allow_cloud_relay ? 'Cloud Relay Enabled' : 'Remote Relay Guarded'}
            </Badge>
          ) : null}
        </div>

        {spConfig ? (
          <div className="mt-4 space-y-3 text-xs">
            <div className="flex flex-wrap gap-2">
              <input
                aria-label="Serverpod Relay URL"
                value={spUrlInput}
                onChange={(e) => setSpUrlInput(e.target.value)}
                className="min-w-64 flex-1 rounded-lg border border-slate-700 bg-slate-950 px-3 py-2 font-mono text-xs text-slate-100"
              />
              <button
                type="button"
                onClick={async () => {
                  try {
                    const updated = await api.request<typeof spConfig>('/sync/serverpod/config', {
                      method: 'PATCH',
                      body: JSON.stringify({ serverpod_url: spUrlInput }),
                    });
                    setSpConfig((prev) => ({ ...(prev ?? updated!), ...updated! }));
                    setSpStatusMsg('Saved Serverpod relay endpoint.');
                  } catch (err) {
                    setSpStatusMsg(err instanceof Error ? err.message : 'Invalid URL');
                  }
                }}
                className="rounded-lg border border-slate-700 px-3 py-2 text-xs text-slate-200 hover:bg-slate-800"
              >
                Save URL
              </button>
              <button
                type="button"
                onClick={async () => {
                  try {
                    const res = await api.request<{ ok: boolean; error?: string }>('/sync/serverpod/push', { method: 'POST' });
                    setSpStatusMsg(res.ok ? 'Pushed governance snapshot & EffectProof receipts to Serverpod.' : (res.error ?? 'Push failed'));
                    await load();
                  } catch (err) {
                    setSpStatusMsg(err instanceof Error ? err.message : 'Push blocked');
                  }
                }}
                className="inline-flex items-center gap-1.5 rounded-lg bg-violet-600 px-3 py-2 text-xs font-medium text-white hover:bg-violet-500"
              >
                <Upload size={13} /> Push Snapshot
              </button>
              <button
                type="button"
                onClick={async () => {
                  try {
                    const res = await api.request<{ ok: boolean; applied: unknown[]; error?: string }>('/sync/serverpod/pull', { method: 'POST' });
                    setSpStatusMsg(res.ok ? `Pulled & executed ${res.applied.length} mobile decision(s).` : (res.error ?? 'Pull failed'));
                    await load();
                  } catch (err) {
                    setSpStatusMsg(err instanceof Error ? err.message : 'Pull blocked');
                  }
                }}
                className="inline-flex items-center gap-1.5 rounded-lg bg-emerald-600 px-3 py-2 text-xs font-medium text-white hover:bg-emerald-500"
              >
                <RefreshCw size={13} /> Pull Decisions
              </button>
            </div>
            <div className="flex flex-wrap items-center justify-between gap-3 rounded-lg border border-slate-800 bg-slate-950/60 p-3">
              <label className="flex items-center gap-2 text-slate-300">
                <input
                  type="checkbox"
                  checked={spConfig.allow_cloud_relay}
                  onChange={async (e) => {
                    const updated = await api.request<typeof spConfig>('/sync/serverpod/config', {
                      method: 'PATCH',
                      body: JSON.stringify({ allow_cloud_relay: e.target.checked }),
                    });
                    setSpConfig((prev) => ({ ...(prev ?? updated!), ...updated! }));
                  }}
                  className="h-4 w-4 accent-violet-600"
                />
                Allow non-loopback Serverpod Cloud Relay while Local-Only AI is active
              </label>
              <span className="font-mono text-[11px] text-slate-400">
                Relay Secret: {spConfig.relay_secret_preview}
              </span>
            </div>
            {spStatusMsg ? (
              <p className="rounded border border-blue-500/30 bg-blue-500/10 p-2.5 text-blue-200">{spStatusMsg}</p>
            ) : null}
          </div>
        ) : null}
      </section>

      {(syncInfo?.recent_syncs ?? []).length > 0 ? (
        <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5">
          <h2 className="mb-3 text-base font-semibold text-slate-100">Gateway Sync Audit</h2>
          <ul className="space-y-2 text-xs text-slate-300">
            {syncInfo?.recent_syncs.map((s) => (
              <li key={s.id} className="rounded border border-slate-800 bg-slate-950/60 p-2.5">
                {s.payload_summary} &bull; <span className="text-slate-500">{new Date(s.synced_at).toLocaleString()}</span>
              </li>
            ))}
          </ul>
        </section>
      ) : null}
    </div>
  );
}

export function ReportsPage() {
  const [summary, setSummary] = useState<Record<string, unknown> | null>(null);

  useEffect(() => {
    api.request<Record<string, unknown>>('/reports/summary').then(setSummary);
  }, []);

  function exportJson() {
    if (!summary) return;
    const blob = new Blob([JSON.stringify(summary, null, 2)], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'pai-assistant-evidence-report.json';
    a.click();
    URL.revokeObjectURL(url);
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-semibold text-slate-100">Reports &amp; Evidence Exports</h1>
          <p className="mt-1 text-sm text-slate-400">
            Unified business, cyber defense, market intelligence, and EffectProof compliance summary.
          </p>
        </div>
        <button
          type="button"
          onClick={exportJson}
          className="inline-flex items-center gap-2 rounded-lg bg-blue-600 px-4 py-2 text-xs font-semibold text-white hover:bg-blue-500"
        >
          <Download size={14} /> Export Evidence Report (JSON)
        </button>
      </div>

      <pre className="overflow-auto rounded-xl border border-slate-800 bg-[#0d1424] p-5 font-mono text-xs text-slate-200">
        {JSON.stringify(summary ?? {}, null, 2)}
      </pre>
    </div>
  );
}

const MODES: OperatingMode[] = [
  'NORMAL',
  'LOCAL_PRIVACY',
  'READ_ONLY',
  'CONTROLLED_AUTOMATION',
  'DEVELOPER',
  'MAINTENANCE',
];

export function SettingsPage({
  health,
  onSettingsChanged,
}: {
  health: SystemHealth | null;
  onSettingsChanged: () => void;
}) {
  const [settings, setSettings] = useState<{
    operating_mode: OperatingMode;
    local_only_mode: boolean;
    auto_approve_level1: boolean;
    emergency_paused: boolean;
  } | null>(null);
  const [bridgeStatus, setBridgeStatus] = useState<string>('');
  const [newPasscode, setNewPasscode] = useState('');
  const [passcodeMsg, setPasscodeMsg] = useState<string | null>(null);

  async function load() {
    setSettings(await api.request<typeof settings>('/settings'));
    const bridge = await api.invokeTauriBridge('get_bridge_status');
    setBridgeStatus(bridge.tauri ? JSON.stringify(bridge.result, null, 2) : (bridge.fallbackReason ?? ''));
  }

  async function savePasscode(e: React.FormEvent) {
    e.preventDefault();
    try {
      await api.setupPasscode({ new_passcode: newPasscode });
      setNewPasscode('');
      setPasscodeMsg('Desktop passcode saved (PBKDF2-HMAC-SHA256).');
    } catch (err) {
      setPasscodeMsg(err instanceof Error ? err.message : 'Failed to save passcode');
    }
  }

  useEffect(() => {
    load();
  }, []);

  async function patch(body: Record<string, unknown>) {
    const updated = await api.request<typeof settings>('/settings', {
      method: 'PATCH',
      body: JSON.stringify(body),
    });
    setSettings(updated);
    if (body.operating_mode) {
      await api.invokeTauriBridge('set_bridge_operating_mode', { mode: body.operating_mode });
    }
    onSettingsChanged();
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold text-slate-100">Settings &amp; Security Governance</h1>
        <p className="mt-1 text-sm text-slate-400">
          Desktop operating modes, enforced local-only inference policy, and Rust Native System Bridge inspection.
        </p>
      </div>

      {settings ? (
        <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
          <section className="space-y-4 rounded-xl border border-slate-800 bg-[#0d1424] p-5">
            <h2 className="text-base font-semibold text-slate-100">Desktop Operating Mode</h2>
            <div className="grid grid-cols-2 gap-2">
              {MODES.map((m) => (
                <button
                  key={m}
                  type="button"
                  onClick={() => patch({ operating_mode: m })}
                  className={`rounded-lg border px-3 py-2 text-left text-xs font-medium ${
                    settings.operating_mode === m
                      ? 'border-blue-500 bg-blue-600/20 text-blue-200'
                      : 'border-slate-800 bg-slate-950/60 text-slate-300 hover:bg-slate-800'
                  }`}
                >
                  {m}
                </button>
              ))}
            </div>
          </section>

          <section className="space-y-4 rounded-xl border border-slate-800 bg-[#0d1424] p-5 text-xs">
            <h2 className="text-base font-semibold text-slate-100">Privacy &amp; Autonomy Controls</h2>
            <label className="flex items-center justify-between rounded-lg border border-slate-800 bg-slate-950/60 p-3">
              <span>Enforce Local-Only AI Inference (Block Cloud Models)</span>
              <input
                type="checkbox"
                checked={settings.local_only_mode}
                onChange={(e) => patch({ local_only_mode: e.target.checked })}
                className="h-4 w-4 accent-blue-600"
              />
            </label>
            <label className="flex items-center justify-between rounded-lg border border-slate-800 bg-slate-950/60 p-3">
              <span>Auto-Execute Level 1 Low-Risk Actions (Drafts/Tasks)</span>
              <input
                type="checkbox"
                checked={settings.auto_approve_level1}
                onChange={(e) => patch({ auto_approve_level1: e.target.checked })}
                className="h-4 w-4 accent-blue-600"
              />
            </label>
            <div className="rounded-lg border border-slate-800 bg-slate-950/60 p-3 text-slate-400">
              Backend: <code>{health?.backend_host ?? '127.0.0.1'}:8742</code> &bull; Key Protection:{' '}
              <code className="text-emerald-300">{health?.key_protection_mode ?? 'WINDOWS_DPAPI'}</code> &bull; Strict Auth:{' '}
              {String(health?.strict_desktop_auth ?? true)}
            </div>
            <form onSubmit={savePasscode} className="space-y-2 rounded-lg border border-slate-800 bg-slate-950/60 p-3">
              <label htmlFor="settings-passcode" className="block font-medium text-slate-200">
                Set / Rotate Local Desktop Passcode (min 6 chars)
              </label>
              <div className="flex gap-2">
                <input
                  id="settings-passcode"
                  type="password"
                  value={newPasscode}
                  onChange={(e) => setNewPasscode(e.target.value)}
                  placeholder="Enter new passcode..."
                  className="flex-1 rounded border border-slate-700 bg-slate-900 px-2.5 py-1.5 text-xs text-slate-100"
                />
                <button
                  type="submit"
                  className="rounded bg-blue-600 px-3 py-1.5 text-xs font-medium text-white hover:bg-blue-500"
                >
                  Save Passcode
                </button>
              </div>
              {passcodeMsg ? <p className="text-[11px] text-emerald-300">{passcodeMsg}</p> : null}
            </form>
          </section>
        </div>
      ) : null}

      <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5">
        <h2 className="mb-2 flex items-center gap-2 text-base font-semibold text-slate-100">
          <Terminal size={16} className="text-blue-400" /> Rust Native System Bridge Status
        </h2>
        <pre className="overflow-auto rounded-lg border border-slate-800 bg-slate-950 p-3 font-mono text-xs text-slate-300">
          {bridgeStatus}
        </pre>
      </section>
    </div>
  );
}
