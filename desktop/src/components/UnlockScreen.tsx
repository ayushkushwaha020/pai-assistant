import { useState } from 'react';
import { KeyRound, Lock, ShieldCheck } from 'lucide-react';
import { api } from '../services/apiClient';
import { Badge } from './Badge';

export function UnlockScreen({
  errorMessage,
  keyProtectionMode,
  onUnlocked,
}: {
  errorMessage: string | null;
  keyProtectionMode?: string;
  onUnlocked: () => Promise<void>;
}) {
  const [mode, setMode] = useState<'passcode' | 'token'>('passcode');
  const [secret, setSecret] = useState('');
  const [busy, setBusy] = useState(false);
  const [localError, setLocalError] = useState<string | null>(errorMessage);

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    if (!secret.trim()) return;
    try {
      setBusy(true);
      setLocalError(null);
      if (mode === 'passcode') {
        api.setManualCredentials({ passcode: secret.trim() });
      } else {
        api.setManualCredentials({ launchToken: secret.trim() });
      }
      await api.ensureSession();
      await onUnlocked();
    } catch (err) {
      setLocalError(err instanceof Error ? err.message : 'Unlock failed');
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="flex min-h-screen items-center justify-center bg-[#070b14] p-6 text-slate-100">
      <div className="w-full max-w-md rounded-2xl border border-slate-800 bg-[#0d1424] p-6 shadow-2xl">
        <div className="flex items-center justify-between">
          <div className="flex items-center gap-2.5">
            <div className="flex h-9 w-9 items-center justify-center rounded-lg bg-blue-600/20 text-blue-400">
              <Lock size={18} />
            </div>
            <div>
              <h1 className="text-lg font-semibold text-slate-100">Unlock PAI ASSISTANT</h1>
              <p className="text-xs text-slate-400">Strict local authentication enforced</p>
            </div>
          </div>
          <Badge tone="green">
            <ShieldCheck size={12} /> {keyProtectionMode ?? 'DPAPI'}
          </Badge>
        </div>

        <div className="mt-5 flex gap-2">
          <button
            type="button"
            onClick={() => setMode('passcode')}
            className={`flex-1 rounded-lg px-3 py-1.5 text-xs font-medium ${
              mode === 'passcode' ? 'bg-blue-600 text-white' : 'bg-slate-900 text-slate-300'
            }`}
          >
            User Passcode
          </button>
          <button
            type="button"
            onClick={() => setMode('token')}
            className={`flex-1 rounded-lg px-3 py-1.5 text-xs font-medium ${
              mode === 'token' ? 'bg-blue-600 text-white' : 'bg-slate-900 text-slate-300'
            }`}
          >
            Launch Token
          </button>
        </div>

        <form onSubmit={submit} className="mt-4 space-y-4">
          <div>
            <label htmlFor="unlock-secret" className="block text-xs font-medium text-slate-300">
              {mode === 'passcode' ? 'Desktop Passcode' : 'Desktop Launch Token (from start_pai.ps1)'}
            </label>
            <input
              id="unlock-secret"
              type="password"
              value={secret}
              onChange={(e) => setSecret(e.target.value)}
              placeholder={mode === 'passcode' ? 'Enter your passcode...' : 'pai_desk_...'}
              className="mt-1.5 w-full rounded-lg border border-slate-700 bg-slate-950 px-3 py-2 text-sm text-slate-100"
            />
          </div>

          {localError ? (
            <p className="rounded-lg border border-rose-500/40 bg-rose-500/10 p-3 text-xs text-rose-200">
              {localError}
            </p>
          ) : null}

          <button
            type="submit"
            disabled={busy}
            className="flex w-full items-center justify-center gap-2 rounded-lg bg-blue-600 px-4 py-2.5 text-sm font-medium text-white hover:bg-blue-500 disabled:opacity-50"
          >
            <KeyRound size={15} /> {busy ? 'Verifying...' : 'Unlock Workspace'}
          </button>
        </form>

        <p className="mt-4 text-[11px] text-slate-500">
          Tip: Launching via <code>.\scripts\start_pai.ps1</code> or the Tauri desktop binary unseals your DPAPI launch token automatically.
        </p>
      </div>
    </div>
  );
}
