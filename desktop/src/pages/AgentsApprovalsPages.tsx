import { useEffect, useState } from 'react';
import { Bot, CheckCircle2, Play, XCircle } from 'lucide-react';
import { api } from '../services/apiClient';
import { Badge } from '../components/Badge';
import { ApprovalEditDialog } from '../components/ApprovalModal';
import type { ApprovalItem } from '../types/api';

export function AgentsPage() {
  const [agents, setAgents] = useState<
    {
      id: string;
      name: string;
      purpose: string;
      version: string;
      status: string;
      max_autonomy_level: number;
      enabled_tools: string[];
      assigned_task_category: string;
      preferred_model: string;
    }[]
  >([]);
  const [runs, setRuns] = useState<
    { id: string; agent_id: string; model_used: string; inference_mode: string; output_summary: string; latency_ms: number; created_at: string }[]
  >([]);
  const [lastOutput, setLastOutput] = useState<string | null>(null);

  async function load() {
    const [a, r] = await Promise.all([
      api.request<typeof agents>('/agents'),
      api.request<typeof runs>('/agent-runs'),
    ]);
    setAgents(a);
    setRuns(r);
  }

  useEffect(() => {
    load();
  }, []);

  async function triggerAgent(agentId: string) {
    const res = await api.request<{ summary?: string; reply?: string }>(`/agents/${agentId}/run`, {
      method: 'POST',
      body: JSON.stringify({ instruction: `Run ${agentId} domain check for Nova Commerce` }),
    });
    setLastOutput(res.summary ?? res.reply ?? 'Completed');
    await load();
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold text-slate-100">AI Agents Architecture</h1>
        <p className="mt-1 text-sm text-slate-400">
          Central Orchestrator and 7 specialized modules operating under deterministic permission boundaries.
        </p>
      </div>

      {lastOutput ? (
        <div className="rounded-lg border border-blue-500/40 bg-blue-500/10 p-3 text-xs text-blue-200">
          {lastOutput}
        </div>
      ) : null}

      <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
        {agents.map((ag) => (
          <article key={ag.id} className="rounded-xl border border-slate-800 bg-[#0d1424] p-5 text-xs">
            <div className="flex items-start justify-between gap-3">
              <div className="flex items-center gap-2">
                <Bot size={16} className="text-blue-400" />
                <div>
                  <h2 className="text-sm font-semibold text-slate-100">{ag.name}</h2>
                  <div className="text-[11px] text-slate-500">v{ag.version} &bull; Task: {ag.assigned_task_category}</div>
                </div>
              </div>
              <div className="flex items-center gap-2">
                <Badge tone="blue">Level {ag.max_autonomy_level}</Badge>
                <Badge>{ag.status}</Badge>
              </div>
            </div>
            <p className="mt-2.5 text-slate-300">{ag.purpose}</p>
            <div className="mt-3 flex flex-wrap gap-1.5">
              {ag.enabled_tools.map((t) => (
                <code key={t} className="rounded bg-slate-900 px-2 py-0.5 text-[11px] text-violet-300">
                  {t}
                </code>
              ))}
            </div>
            <div className="mt-4 flex items-center justify-between border-t border-slate-800 pt-3">
              <span className="text-slate-400">Model: {ag.preferred_model}</span>
              <button
                type="button"
                onClick={() => triggerAgent(ag.id)}
                className="inline-flex items-center gap-1 rounded-lg bg-slate-800 px-3 py-1.5 text-xs font-medium text-slate-100 hover:bg-slate-700"
              >
                <Play size={12} /> Run Agent
              </button>
            </div>
          </article>
        ))}
      </div>

      <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5">
        <h2 className="mb-3 text-base font-semibold text-slate-100">Recent Agent Executions</h2>
        <ul className="space-y-2 text-xs">
          {runs.slice(0, 8).map((r) => (
            <li key={r.id} className="rounded-lg border border-slate-800 bg-slate-950/60 p-3">
              <div className="flex items-center justify-between">
                <span className="font-semibold text-blue-300">{r.agent_id}</span>
                <span className="text-slate-400">{r.inference_mode} &bull; {r.latency_ms}ms</span>
              </div>
              <p className="mt-1 text-slate-300">{r.output_summary}</p>
            </li>
          ))}
        </ul>
      </section>
    </div>
  );
}

export function ApprovalsPage({
  onApprovalsChanged,
}: {
  onApprovalsChanged: () => void;
}) {
  const [items, setItems] = useState<ApprovalItem[]>([]);
  const [editing, setEditing] = useState<ApprovalItem | null>(null);
  const [feedback, setFeedback] = useState<string | null>(null);

  async function load() {
    setItems(await api.request<ApprovalItem[]>('/approvals'));
  }

  useEffect(() => {
    load();
  }, []);

  async function decide(id: string, action: 'approve' | 'reject', editedPayload?: Record<string, unknown>, comment = 'Owner review') {
    const res = await api.request<Record<string, unknown>>(`/approvals/${id}/${action}`, {
      method: 'POST',
      body: JSON.stringify({ edited_payload: editedPayload ?? null, comment }),
    });
    setFeedback(
      action === 'approve'
        ? `Executed & verified via EffectProof (${String(res.verification_status)}) — Receipt #${String(res.receipt_sequence ?? '')}`
        : `Rejected safely — EffectProof receipt ${String(res.receipt_id ?? '')} recorded.`
    );
    await load();
    onApprovalsChanged();
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold text-slate-100">Approval Center</h1>
        <p className="mt-1 text-sm text-slate-400">
          Human authority checkpoint for Level-2 business actions and Level-3 critical operations (replay-protected).
        </p>
      </div>

      {feedback ? (
        <div className="rounded-xl border border-emerald-500/40 bg-emerald-500/10 p-4 text-sm text-emerald-200">
          {feedback}
        </div>
      ) : null}

      {items.length === 0 ? (
        <div className="rounded-xl border border-slate-800 bg-[#0d1424] p-6 text-sm text-slate-400">
          No approval requests logged yet. Run the Nova Commerce instruction in the AI Command Center to generate guarded proposals.
        </div>
      ) : (
        <div className="space-y-3">
          {items.map((ap) => (
            <article key={ap.id} className="rounded-xl border border-slate-800 bg-[#0d1424] p-5">
              <div className="flex flex-wrap items-start justify-between gap-4">
                <div className="space-y-1.5">
                  <div className="flex flex-wrap items-center gap-2">
                    <h2 className="text-base font-semibold text-slate-100">{ap.reason}</h2>
                    <Badge>{ap.status}</Badge>
                    <Badge>{ap.risk_level}</Badge>
                  </div>
                  <p className="text-xs text-slate-400">
                    Type: <code className="text-blue-300">{ap.action_type}</code> &bull; Agent:{' '}
                    <code>{ap.requesting_agent}</code> &bull; Target: <code>{ap.target_resource}</code>
                  </p>
                  <p className="text-xs text-slate-300">Impact: {ap.potential_impact}</p>
                  <pre className="mt-2 max-h-36 overflow-auto rounded-lg border border-slate-800 bg-slate-950 p-2.5 text-[11px] text-slate-300">
                    {JSON.stringify(ap.proposed_payload, null, 2)}
                  </pre>
                </div>

                {ap.status === 'PENDING' ? (
                  <div className="flex flex-wrap gap-2">
                    <button
                      type="button"
                      onClick={() => decide(ap.id, 'approve')}
                      className="inline-flex items-center gap-1.5 rounded-lg bg-emerald-600 px-3 py-2 text-xs font-medium text-white hover:bg-emerald-500"
                    >
                      <CheckCircle2 size={14} /> Approve
                    </button>
                    <button
                      type="button"
                      onClick={() => setEditing(ap)}
                      className="rounded-lg border border-slate-700 px-3 py-2 text-xs text-slate-200 hover:bg-slate-800"
                    >
                      Edit
                    </button>
                    <button
                      type="button"
                      onClick={() => decide(ap.id, 'reject')}
                      className="inline-flex items-center gap-1.5 rounded-lg border border-rose-500/40 px-3 py-2 text-xs text-rose-300 hover:bg-rose-500/15"
                    >
                      <XCircle size={14} /> Reject
                    </button>
                  </div>
                ) : null}
              </div>
            </article>
          ))}
        </div>
      )}

      <ApprovalEditDialog
        item={editing}
        onClose={() => setEditing(null)}
        onConfirm={async (id, payload, comment) => decide(id, 'approve', payload, comment)}
      />
    </div>
  );
}
