import { useEffect, useState } from 'react';
import {
  Bar,
  BarChart,
  CartesianGrid,
  Legend,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';
import { ShieldAlert, TrendingUp } from 'lucide-react';
import { api } from '../services/apiClient';
import { Badge } from '../components/Badge';

export function CyberDefensePage({
  onApprovalsChanged,
}: {
  onApprovalsChanged: () => void;
}) {
  const [data, setData] = useState<{
    assets: { id: string; name: string; component: string; version: string; exposure: string; status: string }[];
    events: { id: string; event_type: string; severity: string; source_ip: string; timestamp: string; summary: string }[];
    vulnerabilities: {
      id: string;
      vulnerability_name: string;
      affected_component: string;
      version: string;
      evidence: string;
      severity: string;
      confidence: number;
      recommended_fix: string;
      requires_restart: boolean;
      approval_requirement: string;
      status: string;
    }[];
    local_hygiene: { check: string; component: string; status: string; evidence: string }[];
  } | null>(null);
  const [scanSummary, setScanSummary] = useState<string | null>(null);

  async function load() {
    setData(await api.request<typeof data>('/security/events'));
  }

  useEffect(() => {
    load();
  }, []);

  async function runScan() {
    const res = await api.request<{ summary: string }>('/security/analyze-logs', { method: 'POST' });
    setScanSummary(res.summary);
    await load();
    onApprovalsChanged();
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-semibold text-slate-100">Cyber Defense</h1>
          <p className="mt-1 text-sm text-slate-400">
            Authorized asset telemetry, safe local workspace hygiene checks, prompt-injection defense, and EffectProof-verified remediations.
          </p>
        </div>
        <button
          type="button"
          onClick={runScan}
          className="inline-flex items-center gap-2 rounded-lg bg-rose-600 px-4 py-2 text-xs font-semibold text-white hover:bg-rose-500"
        >
          <ShieldAlert size={14} /> Run Security Analysis
        </button>
      </div>

      {scanSummary ? (
        <div className="rounded-lg border border-emerald-500/40 bg-emerald-500/10 p-3 text-xs text-emerald-200">
          {scanSummary}
        </div>
      ) : null}

      <div className="grid grid-cols-1 gap-4 lg:grid-cols-3">
        {(data?.local_hygiene ?? []).map((h) => (
          <div key={h.check} className="rounded-xl border border-slate-800 bg-[#0d1424] p-4 text-xs">
            <div className="flex items-center justify-between">
              <span className="font-semibold text-slate-100">{h.check}</span>
              <Badge>{h.status}</Badge>
            </div>
            <p className="mt-1.5 text-slate-400">{h.evidence}</p>
          </div>
        ))}
      </div>

      <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5">
        <h2 className="mb-3 text-base font-semibold text-slate-100">Vulnerability &amp; Anomaly Findings</h2>
        <div className="overflow-x-auto">
          <table className="w-full text-left text-xs">
            <caption className="visually-hidden">Vulnerability findings</caption>
            <thead className="border-b border-slate-800 text-slate-400">
              <tr>
                <th scope="col" className="pb-2.5 pr-4">Finding</th>
                <th scope="col" className="pb-2.5 pr-4">Component</th>
                <th scope="col" className="pb-2.5 pr-4">Severity</th>
                <th scope="col" className="pb-2.5 pr-4">Restart</th>
                <th scope="col" className="pb-2.5 pr-4">Approval</th>
                <th scope="col" className="pb-2.5">Status</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-800/70 text-slate-200">
              {(data?.vulnerabilities ?? []).map((v) => (
                <tr key={v.id}>
                  <td className="py-3 pr-4">
                    <div className="font-semibold text-slate-100">{v.vulnerability_name}</div>
                    <div className="mt-0.5 text-slate-400">{v.evidence}</div>
                    <div className="mt-1 text-blue-300">Fix: {v.recommended_fix}</div>
                  </td>
                  <td className="py-3 pr-4 font-mono">{v.affected_component} ({v.version})</td>
                  <td className="py-3 pr-4"><Badge>{v.severity}</Badge></td>
                  <td className="py-3 pr-4">{v.requires_restart ? 'Yes' : 'No'}</td>
                  <td className="py-3 pr-4"><Badge tone="blue">{v.approval_requirement}</Badge></td>
                  <td className="py-3"><Badge>{v.status}</Badge></td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>

      <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5">
        <h2 className="mb-3 text-base font-semibold text-slate-100">Incident &amp; Telemetry Timeline</h2>
        <ul className="space-y-2.5">
          {(data?.events ?? []).map((e) => (
            <li key={e.id} className="flex flex-wrap items-start justify-between gap-3 rounded-lg border border-slate-800 bg-slate-950/60 p-3 text-xs">
              <div>
                <div className="font-semibold text-slate-100">{e.event_type} &bull; {e.source_ip}</div>
                <p className="mt-1 text-slate-400">{e.summary}</p>
                <div className="mt-1 font-mono text-[10px] text-slate-500">{e.timestamp}</div>
              </div>
              <Badge>{e.severity}</Badge>
            </li>
          ))}
        </ul>
      </section>
    </div>
  );
}

export function MarketIntelligencePage() {
  const [data, setData] = useState<{
    competitors: { id: string; name: string; flagship_sku_overlap: string; current_price_usd: number; previous_price_usd: number; monitoring_mode: string; website: string }[];
    observations: {
      id: string;
      competitor_name: string;
      source: string;
      source_url: string;
      publication_date: string;
      detected_change: string;
      supporting_evidence: string;
      possible_impact: string;
      confidence_level: string;
      uncertainty: string;
      suggested_action: string;
    }[];
  } | null>(null);

  async function load() {
    setData(await api.request<typeof data>('/market/alerts'));
  }

  useEffect(() => {
    load();
  }, []);

  const priceChart = (data?.competitors ?? []).map((c) => ({
    name: c.name,
    Previous: c.previous_price_usd,
    Current: c.current_price_usd,
  }));

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-semibold text-slate-100">Market Intelligence</h1>
          <p className="mt-1 text-sm text-slate-400">
            Verified competitor observations separated cleanly from commercial interpretations and uncertainty.
          </p>
        </div>
        <button
          type="button"
          onClick={async () => {
            await api.request('/market/scan', { method: 'POST' });
            await load();
          }}
          className="inline-flex items-center gap-2 rounded-lg bg-blue-600 px-4 py-2 text-xs font-semibold text-white hover:bg-blue-500"
        >
          <TrendingUp size={14} /> Refresh Market Scan
        </button>
      </div>

      <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5">
        <h2 className="mb-3 text-base font-semibold text-slate-100">
          Competitor Price Tracking (Previous vs Current USD)
        </h2>
        <div className="h-56 w-full">
          <ResponsiveContainer width="100%" height="100%">
            <BarChart data={priceChart}>
              <CartesianGrid strokeDasharray="3 3" stroke="#1e293b" />
              <XAxis dataKey="name" stroke="#94a3b8" fontSize={12} />
              <YAxis stroke="#94a3b8" fontSize={12} />
              <Tooltip
                contentStyle={{ backgroundColor: '#0f172a', borderColor: '#334155', borderRadius: 8 }}
              />
              <Legend />
              <Bar dataKey="Previous" fill="#64748b" radius={[4, 4, 0, 0]} />
              <Bar dataKey="Current" fill="#3b82f6" radius={[4, 4, 0, 0]} />
            </BarChart>
          </ResponsiveContainer>
        </div>
      </section>

      <div className="space-y-4">
        {(data?.observations ?? []).map((obs) => (
          <article key={obs.id} className="rounded-xl border border-slate-800 bg-[#0d1424] p-5 text-xs">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div>
                <h2 className="text-base font-semibold text-slate-100">{obs.competitor_name}</h2>
                <p className="text-slate-400">
                  Source: {obs.source} &bull; Published: {obs.publication_date} &bull;{' '}
                  <span className="font-mono text-blue-300">{obs.source_url}</span>
                </p>
              </div>
              <Badge tone="blue">{obs.confidence_level}</Badge>
            </div>
            <div className="mt-3 grid grid-cols-1 gap-3 md:grid-cols-2">
              <div className="rounded-lg border border-slate-800 bg-slate-950/60 p-3">
                <div className="font-semibold text-emerald-300">Verified Observed Change</div>
                <p className="mt-1 text-slate-200">{obs.detected_change}</p>
                <p className="mt-1.5 text-slate-400">Evidence: {obs.supporting_evidence}</p>
              </div>
              <div className="rounded-lg border border-slate-800 bg-slate-950/60 p-3">
                <div className="font-semibold text-amber-300">Interpretation &amp; Uncertainty</div>
                <p className="mt-1 text-slate-200">{obs.possible_impact}</p>
                <p className="mt-1.5 text-slate-400">Uncertainty: {obs.uncertainty}</p>
              </div>
            </div>
            <p className="mt-3 text-blue-200">
              <strong>Suggested Action:</strong> {obs.suggested_action}
            </p>
          </article>
        ))}
      </div>
    </div>
  );
}
