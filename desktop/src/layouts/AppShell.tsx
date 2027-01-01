import React from 'react';
import {
  Activity,
  Bot,
  Brain,
  Briefcase,
  CheckSquare,
  Cpu,
  FileBarChart,
  FolderGit2,
  FolderKanban,
  Gamepad2,
  LayoutDashboard,
  Link2,
  PauseCircle,
  PlayCircle,
  Settings,
  ShieldAlert,
  ShieldCheck,
  Smartphone,
  Terminal,
  TrendingUp,
  User,
} from 'lucide-react';
import type { NavSectionId, SystemHealth } from '../types/api';
import { Badge } from '../components/Badge';

export interface NavItem {
  id: NavSectionId;
  label: string;
  icon: React.ReactNode;
}

export const NAV_ITEMS: NavItem[] = [
  { id: 'overview', label: 'Overview', icon: <LayoutDashboard size={16} /> },
  { id: 'command-center', label: 'AI Command Center', icon: <Terminal size={16} /> },
  { id: 'personal', label: 'Personal Assistant', icon: <User size={16} /> },
  { id: 'workspace', label: 'Workspace Intelligence', icon: <FolderKanban size={16} /> },
  { id: 'operations', label: 'Business Operations', icon: <Briefcase size={16} /> },
  { id: 'cyber-defense', label: 'Cyber Defense', icon: <ShieldAlert size={16} /> },
  { id: 'market', label: 'Market Intelligence', icon: <TrendingUp size={16} /> },
  { id: 'agents', label: 'AI Agents', icon: <Bot size={16} /> },
  { id: 'approvals', label: 'Approval Center', icon: <CheckSquare size={16} /> },
  { id: 'effectproof', label: 'EffectProof', icon: <ShieldCheck size={16} /> },
  { id: 'memory', label: 'Memory & Learning', icon: <Brain size={16} /> },
  { id: 'models', label: 'Local Model Manager', icon: <Cpu size={16} /> },
  { id: 'integrations', label: 'Integrations', icon: <Link2 size={16} /> },
  { id: 'devices', label: 'Device Sync', icon: <Smartphone size={16} /> },
  { id: 'reports', label: 'Reports', icon: <FileBarChart size={16} /> },
  { id: 'settings', label: 'Settings', icon: <Settings size={16} /> },
];

export const EXTENSION_NAV_ITEMS: NavItem[] = [
  { id: 'projects', label: 'PR Copilot & Repos', icon: <FolderGit2 size={16} /> },
  { id: 'game-zone', label: 'Game Zone', icon: <Gamepad2 size={16} /> },
];

export function AppShell({
  activeNav,
  onSelectNav,
  health,
  pendingApprovalsCount,
  onToggleEmergencyPause,
  children,
}: {
  activeNav: NavSectionId;
  onSelectNav: (id: NavSectionId) => void;
  health: SystemHealth | null;
  pendingApprovalsCount: number;
  onToggleEmergencyPause: () => Promise<void>;
  children: React.ReactNode;
}) {
  return (
    <div className="flex h-screen w-screen overflow-hidden bg-[#070b14] text-slate-100">
      <a
        href="#main-content"
        className="visually-hidden fixed left-3 top-3 z-50 rounded-md bg-blue-600 px-3 py-2 text-sm font-medium text-white"
      >
        Skip to main content
      </a>

      {/* Left Sidebar */}
      <aside className="flex w-64 shrink-0 flex-col border-r border-slate-800/90 bg-[#0a101d]">
        <div className="border-b border-slate-800 px-4 py-4">
          <div className="flex items-center gap-2.5">
            <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-gradient-to-br from-blue-600 to-violet-600 font-bold text-white shadow">
              P
            </div>
            <div>
              <div className="text-sm font-bold tracking-wide text-slate-100">PAI ASSISTANT</div>
              <div className="text-[11px] text-slate-400">Nova Commerce Workspace</div>
            </div>
          </div>
        </div>

        <nav aria-label="Primary" className="flex-1 overflow-y-auto px-2.5 py-3">
          <ul className="space-y-0.5">
            {NAV_ITEMS.map((item) => {
              const active = item.id === activeNav;
              return (
                <li key={item.id}>
                  <button
                    type="button"
                    onClick={() => onSelectNav(item.id)}
                    aria-current={active ? 'page' : undefined}
                    className={`flex w-full items-center justify-between rounded-lg px-3 py-2 text-left text-xs font-medium transition-colors ${
                      active
                        ? 'bg-blue-600/20 text-blue-200 ring-1 ring-blue-500/40'
                        : 'text-slate-300 hover:bg-slate-800/70 hover:text-white'
                    }`}
                  >
                    <span className="flex items-center gap-2.5">
                      <span className={active ? 'text-blue-400' : 'text-slate-400'}>{item.icon}</span>
                      <span>{item.label}</span>
                    </span>
                    {item.id === 'approvals' && pendingApprovalsCount > 0 ? (
                      <span className="rounded-full bg-amber-500/20 px-1.5 py-0.5 text-[10px] font-semibold text-amber-300">
                        {pendingApprovalsCount}
                      </span>
                    ) : null}
                  </button>
                </li>
              );
            })}
          </ul>

          <div className="mt-4 border-t border-slate-800/80 pt-3">
            <div className="mb-1.5 px-3 text-[10px] font-semibold uppercase tracking-wider text-slate-500">
              Studio &amp; Portfolio
            </div>
            <ul className="space-y-0.5">
              {EXTENSION_NAV_ITEMS.map((item) => {
                const active = item.id === activeNav;
                return (
                  <li key={item.id}>
                    <button
                      type="button"
                      onClick={() => onSelectNav(item.id)}
                      aria-current={active ? 'page' : undefined}
                      className={`flex w-full items-center justify-between rounded-lg px-3 py-2 text-left text-xs font-medium transition-colors ${
                        active
                          ? 'bg-violet-600/20 text-violet-200 ring-1 ring-violet-500/40'
                          : 'text-slate-300 hover:bg-slate-800/70 hover:text-white'
                      }`}
                    >
                      <span className="flex items-center gap-2.5">
                        <span className={active ? 'text-violet-400' : 'text-slate-400'}>{item.icon}</span>
                        <span>{item.label}</span>
                      </span>
                    </button>
                  </li>
                );
              })}
            </ul>
          </div>
        </nav>

        <div className="border-t border-slate-800 p-3 text-[11px] text-slate-400">
          <div className="flex items-center justify-between">
            <span>Local Runtime</span>
            <Badge tone={health?.ollama_available ? 'green' : 'amber'}>
              {health?.ollama_available ? 'Ollama Ready' : 'Fallback Mode'}
            </Badge>
          </div>
          <div className="mt-1.5 truncate text-[10px] text-slate-500">
            Think. Protect. Execute. Verify. Evolve.
          </div>
        </div>
      </aside>

      {/* Main Content Area */}
      <div className="flex min-w-0 flex-1 flex-col">
        <header className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-800 bg-[#0a101d]/90 px-6 py-3">
          <div className="flex flex-wrap items-center gap-2">
            <Badge tone="blue">
              <Activity size={12} /> {health?.operating_mode ?? 'LOADING'}
            </Badge>
            <Badge tone={health?.local_only_mode ? 'violet' : 'amber'}>
              {health?.local_only_mode ? 'Local-Only Enforced' : 'Hybrid Sources Enabled'}
            </Badge>
            {health?.emergency_paused ? (
              <Badge tone="red">EMERGENCY PAUSED</Badge>
            ) : (
              <Badge tone="green">EffectProof Guarded</Badge>
            )}
          </div>

          <div className="flex items-center gap-3">
            <span className="text-xs text-slate-400">
              Loopback: <code className="text-slate-300">{health?.backend_host ?? '127.0.0.1'}:8742</code>
            </span>
            <button
              type="button"
              onClick={onToggleEmergencyPause}
              className={`inline-flex items-center gap-1.5 rounded-lg border px-3 py-1.5 text-xs font-medium transition-colors ${
                health?.emergency_paused
                  ? 'border-emerald-500/40 bg-emerald-500/15 text-emerald-200 hover:bg-emerald-500/25'
                  : 'border-rose-500/40 bg-rose-500/15 text-rose-200 hover:bg-rose-500/25'
              }`}
            >
              {health?.emergency_paused ? <PlayCircle size={14} /> : <PauseCircle size={14} />}
              {health?.emergency_paused ? 'Resume Autonomy' : 'Emergency Pause'}
            </button>
          </div>
        </header>

        <main id="main-content" tabIndex={-1} className="flex-1 overflow-y-auto p-6">
          {children}
        </main>
      </div>
    </div>
  );
}
