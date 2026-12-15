import { useEffect, useState } from 'react';
import {
  Bar,
  BarChart,
  CartesianGrid,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';
import {
  AlertTriangle,
  ArrowRight,
  Cpu,
  ShieldAlert,
  ShieldCheck,
  TrendingUp,
} from 'lucide-react';
import { api } from '../services/apiClient';
import { StatCard } from '../components/StatCard';
import { Badge } from '../components/Badge';
import type { NavSectionId, SystemHealth } from '../types/api';

interface OverviewData {
  reports: {
    business_summary: {
      total_invoices: number;
      overdue_invoices: number;
      delayed_orders: number;
      delayed_revenue_at_risk_usd: number;
    };
    security_summary: {
      total_findings: number;
      open_findings: number;
      remediated_findings: number;
    };
    market_summary: { active_alerts: number };
    effectproof_summary: {
      total_receipts: number;
      verified: number;
      rejected: number;
      discrepancies: number;
      chain_intact: boolean;
    };
  };
  approvals: { id: string; reason: string; risk_level: string; status: string; requesting_agent: string }[];
  market: { observations: { id: string; competitor_name: string; detected_change: string; confidence_level: string }[] };
  security: { events: { id: string; event_type: string; severity: string; summary: string }[] };
  runs: { id: string; agent_id: string; output_summary: string; inference_mode: string; created_at: string }[];
}

export function OverviewPage({
  health,
  onNavigate,
}: {
  health: SystemHealth | null;
  onNavigate: (nav: NavSectionId) => void;
}) {
  const [data, setData] = useState<OverviewData | null>(null);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    let active = true;
    async function load() {
      try {
        const [reports, approvals, market, security, runs] = await Promise.all([
          api.request<OverviewData['reports']>('/reports/summary'),
          api.request<OverviewData['approvals']>('/approvals'),
          api.request<OverviewData['market']>('/market/alerts'),
          api.request<OverviewData['security']>('/security/events'),
          api.request<OverviewData['runs']>('/agent-runs'),
        ]);
        if (active) {
          setData({ reports, approvals, market, security, runs });
        }
      } catch (err) {
        if (active) setError(err instanceof Error ? err.message : 'Failed to load overview');
      }
    }
    load();
    return () => {
      active = false;
    };
  }, []);

  if (error) {
    return (
      <div className="rounded-xl border border-rose-500/40 bg-rose-500/10 p-4 text-sm text-rose-200">
        {error}
      </div>
    );
  }

  const pendingApprovals = (data?.approvals ?? []).filter((a) => a.status === 'PENDING');
  const chartData = data
    ? [
        { name: 'Verified', count: data.reports.effectproof_summary.verified },
        { name: 'Rejected', count: data.reports.effectproof_summary.rejected },
        { name: 'Discrepancy', count: data.reports.effectproof_summary.discrepancies },
        { name: 'Pending Appr.', count: pendingApprovals.length },
      ]
    : [];

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-semibold tracking-tight text-slate-100">
            Executive Overview — Nova Commerce
          </h1>
          <p className="mt-1 text-sm text-slate-400">
            Live business telemetry, security posture, local AI health, and EffectProof assurance.
          </p>
        </div>
        <button
          type="button"
          onClick={() => onNavigate('command-center')}
          className="inline-flex items-center gap-2 rounded-lg bg-blue-600 px-4 py-2 text-sm font-medium text-white hover:bg-blue-500"
        >
          Open AI Command Center <ArrowRight size={15} />
        </button>
      </div>

      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard
          label="Revenue At Risk (Delayed)"
          value={`$${(data?.reports.business_summary.delayed_revenue_at_risk_usd ?? 0).toLocaleString()}`}
          subtext={`${data?.reports.business_summary.delayed_orders ?? 0} delayed orders / ${data?.reports.business_summary.overdue_invoices ?? 0} overdue invoice`}
          accent="amber"
          icon={<AlertTriangle size={16} />}
        />
        <StatCard
          label="Open Cyber Findings"
          value={data?.reports.security_summary.open_findings ?? 0}
          subtext={`${data?.reports.security_summary.remediated_findings ?? 0} remediated via EffectProof`}
          accent="red"
          icon={<ShieldAlert size={16} />}
        />
        <StatCard
          label="EffectProof Chain"
          value={data?.reports.effectproof_summary.chain_intact ? 'INTACT' : 'ALERT'}
          subtext={`${data?.reports.effectproof_summary.verified ?? 0} verified / ${data?.reports.effectproof_summary.total_receipts ?? 0} total receipts`}
          accent="green"
          icon={<ShieldCheck size={16} />}
        />
        <StatCard
          label="Local Intelligence"
          value={health?.ollama_available ? `${health.installed_models.length} Model(s)` : 'Standby'}
          subtext={health?.local_only_mode ? 'Enforced Local-Only Policy' : 'Hybrid Mode'}
          accent="violet"
          icon={<Cpu size={16} />}
        />
      </div>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
        {/* Real SQLite EffectProof & Governance Activity Chart */}
        <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5 lg:col-span-2">
          <div className="mb-4 flex items-center justify-between">
            <div>
              <h2 className="text-base font-semibold text-slate-100">
                Action Governance &amp; Verification Telemetry
              </h2>
              <p className="text-xs text-slate-400">
                Actual SQLite counts across EffectProof outcomes and human approvals.
              </p>
            </div>
            <Badge tone="green">
              {data?.reports.effectproof_summary.chain_intact ? 'Ed25519 Verified' : 'Check Integrity'}
            </Badge>
          </div>
          <div className="h-56 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={chartData}>
                <CartesianGrid strokeDasharray="3 3" stroke="#1e293b" />
                <XAxis dataKey="name" stroke="#94a3b8" fontSize={12} />
                <YAxis allowDecimals={false} stroke="#94a3b8" fontSize={12} />
                <Tooltip
                  contentStyle={{
                    backgroundColor: '#0f172a',
                    borderColor: '#334155',
                    borderRadius: 8,
                    color: '#f1f5f9',
                  }}
                />
                <Bar dataKey="count" fill="#3b82f6" radius={[6, 6, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          </div>
        </section>

        {/* Pending Approvals Card */}
        <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5">
          <div className="mb-3 flex items-center justify-between">
            <h2 className="text-base font-semibold text-slate-100">Pending Approvals</h2>
            <button
              type="button"
              onClick={() => onNavigate('approvals')}
              className="text-xs font-medium text-blue-400 hover:underline"
            >
              Review all ({pendingApprovals.length})
            </button>
          </div>
          {pendingApprovals.length === 0 ? (
            <p className="rounded-lg border border-slate-800 bg-slate-950/60 p-4 text-xs text-slate-400">
              No pending Level-2/3 actions. Run an analysis in the AI Command Center to generate proposals.
            </p>
          ) : (
            <ul className="space-y-2.5">
              {pendingApprovals.slice(0, 4).map((ap) => (
                <li
                  key={ap.id}
                  className="rounded-lg border border-slate-800 bg-slate-950/70 p-3 text-xs"
                >
                  <div className="flex items-center justify-between gap-2">
                    <span className="font-medium text-slate-200">{ap.requesting_agent}</span>
                    <Badge>{ap.risk_level}</Badge>
                  </div>
                  <p className="mt-1 line-clamp-2 text-slate-400">{ap.reason}</p>
                </li>
              ))}
            </ul>
          )}
        </section>
      </div>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
        <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5">
          <div className="mb-3 flex items-center justify-between">
            <h2 className="flex items-center gap-2 text-base font-semibold text-slate-100">
              <ShieldAlert size={16} className="text-rose-400" /> Recent Security Events
            </h2>
            <button
              type="button"
              onClick={() => onNavigate('cyber-defense')}
              className="text-xs text-blue-400 hover:underline"
            >
              Cyber Defense
            </button>
          </div>
          <ul className="space-y-2">
            {(data?.security.events ?? []).slice(0, 4).map((evt) => (
              <li
                key={evt.id}
                className="flex items-start justify-between gap-3 rounded-lg border border-slate-800 bg-slate-950/60 p-3 text-xs"
              >
                <div>
                  <div className="font-medium text-slate-200">{evt.event_type}</div>
                  <p className="mt-0.5 text-slate-400">{evt.summary}</p>
                </div>
                <Badge>{evt.severity}</Badge>
              </li>
            ))}
          </ul>
        </section>

        <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5">
          <div className="mb-3 flex items-center justify-between">
            <h2 className="flex items-center gap-2 text-base font-semibold text-slate-100">
              <TrendingUp size={16} className="text-blue-400" /> Market Intelligence Alerts
            </h2>
            <button
              type="button"
              onClick={() => onNavigate('market')}
              className="text-xs text-blue-400 hover:underline"
            >
              View market
            </button>
          </div>
          <ul className="space-y-2">
            {(data?.market.observations ?? []).slice(0, 4).map((obs) => (
              <li
                key={obs.id}
                className="rounded-lg border border-slate-800 bg-slate-950/60 p-3 text-xs"
              >
                <div className="flex items-center justify-between gap-2">
                  <span className="font-semibold text-slate-200">{obs.competitor_name}</span>
                  <Badge tone="blue">{obs.confidence_level.split(' ')[0]}</Badge>
                </div>
                <p className="mt-1 text-slate-300">{obs.detected_change}</p>
              </li>
            ))}
          </ul>
        </section>
      </div>
    </div>
  );
}
