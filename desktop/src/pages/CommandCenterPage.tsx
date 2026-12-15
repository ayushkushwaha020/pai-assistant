import { useEffect, useState } from 'react';
import {
  Bot,
  CheckCircle2,
  FileText,
  Play,
  Send,
  ShieldAlert,
  ShieldCheck,
  Sparkles,
  XCircle,
} from 'lucide-react';
import { api } from '../services/apiClient';
import { Badge } from '../components/Badge';
import { ApprovalEditDialog } from '../components/ApprovalModal';
import type { ApprovalItem, ChatResponse } from '../types/api';

const NOVA_DEMO_PROMPT =
  'Analyze my business, identify important supplier issues, check security activity, monitor competitor changes and prepare the actions I should take.';

interface ConversationSummary {
  id: string;
  title: string;
  workspace_scope: string;
  created_at: string;
}

export function CommandCenterPage({
  onApprovalsChanged,
}: {
  onApprovalsChanged: () => void;
}) {
  const [instruction, setInstruction] = useState(NOVA_DEMO_PROMPT);
  const [conversations, setConversations] = useState<ConversationSummary[]>([]);
  const [result, setResult] = useState<ChatResponse | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [editingApproval, setEditingApproval] = useState<ApprovalItem | null>(null);
  const [actionBanner, setActionBanner] = useState<string | null>(null);
  const [lastReceipt, setLastReceipt] = useState<Record<string, unknown> | null>(null);

  async function refreshHistory() {
    try {
      const list = await api.request<ConversationSummary[]>('/conversations');
      setConversations(list);
    } catch {
      // ignore initial
    }
  }

  useEffect(() => {
    refreshHistory();
  }, []);

  async function handleSend(promptText?: string) {
    const query = (promptText ?? instruction).trim();
    if (!query) return;
    try {
      setBusy(true);
      setError(null);
      setActionBanner(null);
      const res = await api.request<ChatResponse>('/chat', {
        method: 'POST',
        body: JSON.stringify({
          instruction: query,
          workspace_scope: 'BUSINESS',
          use_local_llm: true,
        }),
      });
      setResult(res);
      await refreshHistory();
      onApprovalsChanged();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Orchestrator request failed');
    } finally {
      setBusy(false);
    }
  }

  async function handleApprove(approvalId: string, editedPayload?: Record<string, unknown>, comment = 'Approved by owner') {
    try {
      setError(null);
      const res = await api.request<Record<string, unknown>>(`/approvals/${approvalId}/approve`, {
        method: 'POST',
        body: JSON.stringify({ edited_payload: editedPayload ?? null, comment }),
      });
      setLastReceipt(res);
      setActionBanner(
        'Business intelligence completed. Security policies enforced. Authorized action executed. Outcome independently verified.'
      );
      if (result?.pending_approvals) {
        setResult({
          ...result,
          pending_approvals: result.pending_approvals.filter((a) => a.id !== approvalId),
        });
      }
      onApprovalsChanged();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Approval execution failed');
    }
  }

  async function handleReject(approvalId: string) {
    try {
      setError(null);
      await api.request(`/approvals/${approvalId}/reject`, {
        method: 'POST',
        body: JSON.stringify({ comment: 'Rejected in AI Command Center' }),
      });
      if (result?.pending_approvals) {
        setResult({
          ...result,
          pending_approvals: result.pending_approvals.filter((a) => a.id !== approvalId),
        });
      }
      onApprovalsChanged();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Rejection failed');
    }
  }

  return (
    <div className="grid grid-cols-1 gap-6 xl:grid-cols-4">
      {/* Left History Column */}
      <aside className="rounded-xl border border-slate-800 bg-[#0d1424] p-4 xl:col-span-1">
        <h2 className="text-sm font-semibold text-slate-100">Conversation History</h2>
        <p className="mt-1 text-xs text-slate-400">Audited sessions in Nova Commerce</p>
        <div className="mt-3 space-y-2">
          <button
            type="button"
            onClick={() => {
              setInstruction(NOVA_DEMO_PROMPT);
              handleSend(NOVA_DEMO_PROMPT);
            }}
            disabled={busy}
            className="flex w-full items-center justify-center gap-2 rounded-lg bg-gradient-to-r from-blue-600 to-violet-600 px-3 py-2 text-xs font-semibold text-white hover:opacity-95 disabled:opacity-50"
          >
            <Play size={14} /> Run Nova Commerce Demo
          </button>
          <ul className="mt-3 space-y-1.5">
            {conversations.slice(0, 8).map((c) => (
              <li key={c.id} className="rounded-lg border border-slate-800 bg-slate-950/60 p-2.5 text-xs">
                <div className="line-clamp-2 font-medium text-slate-200">{c.title}</div>
                <div className="mt-1 text-[10px] text-slate-500">
                  {new Date(c.created_at).toLocaleString()}
                </div>
              </li>
            ))}
          </ul>
        </div>
      </aside>

      {/* Main Command Workspace */}
      <div className="space-y-5 xl:col-span-3">
        <div>
          <h1 className="text-2xl font-semibold text-slate-100">AI Command Center</h1>
          <p className="mt-1 text-sm text-slate-400">
            Single conversational interface coordinating local intelligence, specialist agents, policy checks, and EffectProof.
          </p>
        </div>

        <form
          onSubmit={(e) => {
            e.preventDefault();
            handleSend();
          }}
          className="rounded-xl border border-slate-800 bg-[#0d1424] p-4"
        >
          <label htmlFor="pai-command-input" className="block text-xs font-medium text-slate-300">
            Natural-Language Instruction
          </label>
          <textarea
            id="pai-command-input"
            rows={3}
            value={instruction}
            onChange={(e) => setInstruction(e.target.value)}
            placeholder="Ask PAI ASSISTANT to analyze business operations, emails, security logs, or market changes..."
            className="mt-2 w-full rounded-lg border border-slate-700 bg-slate-950 p-3 text-sm text-slate-100 placeholder-slate-500"
          />
          <div className="mt-3 flex flex-wrap items-center justify-between gap-3">
            <div className="flex flex-wrap gap-2">
              <button
                type="button"
                onClick={() => setInstruction('Find all customer emails that have not received a response and prepare replies.')}
                className="rounded-md border border-slate-700 px-2.5 py-1 text-xs text-slate-300 hover:bg-slate-800"
              >
                Unanswered Emails
              </button>
              <button
                type="button"
                onClick={() => setInstruction('Check my system for security vulnerabilities and inspect suspicious emails.')}
                className="rounded-md border border-slate-700 px-2.5 py-1 text-xs text-slate-300 hover:bg-slate-800"
              >
                Cyber Defense Audit
              </button>
              <button
                type="button"
                onClick={() => setInstruction('Monitor my competitors and tell me about important price changes.')}
                className="rounded-md border border-slate-700 px-2.5 py-1 text-xs text-slate-300 hover:bg-slate-800"
              >
                Competitor Watch
              </button>
            </div>
            <button
              type="submit"
              disabled={busy}
              className="inline-flex items-center gap-2 rounded-lg bg-blue-600 px-4 py-2 text-sm font-medium text-white hover:bg-blue-500 disabled:opacity-50"
            >
              <Send size={15} /> {busy ? 'Orchestrating...' : 'Execute Instruction'}
            </button>
          </div>
        </form>

        {error ? (
          <div className="rounded-xl border border-rose-500/40 bg-rose-500/10 p-4 text-sm text-rose-200">
            {error}
          </div>
        ) : null}

        {actionBanner ? (
          <div className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-emerald-500/40 bg-emerald-500/10 p-4 text-sm text-emerald-200">
            <div className="flex items-center gap-2 font-medium">
              <ShieldCheck size={18} />
              <span>{actionBanner}</span>
            </div>
            {lastReceipt?.receipt_id ? (
              <Badge tone="green">
                Receipt #{String(lastReceipt.receipt_sequence)} &bull; {String(lastReceipt.verification_status)}
              </Badge>
            ) : null}
          </div>
        ) : null}

        {result ? (
          <div className="space-y-5">
            {/* Orchestrator Summary */}
            <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <div className="flex items-center gap-2 text-sm font-semibold text-slate-100">
                  <Sparkles size={16} className="text-violet-400" /> Orchestrator Synthesis
                </div>
                <div className="flex flex-wrap items-center gap-2">
                  <Badge tone={result.inference?.live_llm_used ? 'green' : 'amber'}>
                    {result.inference?.inference_mode ?? 'GROUNDED'}
                  </Badge>
                  <Badge tone="blue">{result.inference?.model_used ?? 'local'}</Badge>
                  {result.latency_ms ? <Badge tone="neutral">{result.latency_ms} ms</Badge> : null}
                </div>
              </div>
              {result.blocked ? (
                <p className="mt-3 rounded-lg border border-rose-500/40 bg-rose-500/10 p-3 text-sm text-rose-200">
                  Blocked by policy: {result.reason}
                </p>
              ) : (
                <p className="mt-3 whitespace-pre-wrap text-sm leading-relaxed text-slate-200">
                  {result.reply}
                </p>
              )}
              {result.inference?.error ? (
                <p className="mt-2 text-xs text-amber-300">
                  Local model notice: {result.inference.error} (Displayed structured specialist evidence below.)
                </p>
              ) : null}
            </section>

            {/* Security Blocks / Prompt Injections */}
            {(result.blocked_events?.length ?? 0) > 0 ? (
              <section className="rounded-xl border border-rose-500/40 bg-rose-500/10 p-4">
                <h2 className="flex items-center gap-2 text-sm font-semibold text-rose-200">
                  <ShieldAlert size={16} /> Untrusted Instructions &amp; Policy Blocks ({result.blocked_events?.length})
                </h2>
                <ul className="mt-2 space-y-2 text-xs text-rose-100">
                  {result.blocked_events?.map((ev, idx) => (
                    <li key={idx} className="rounded-lg border border-rose-500/30 bg-slate-950/60 p-3">
                      <div className="font-semibold">
                        {String(ev.disposition ?? ev.blocked_code ?? 'BLOCKED')} — {String(ev.email_id ?? ev.document_id ?? ev.action_id ?? '')}
                      </div>
                      <p className="mt-1 text-rose-200/90">
                        {String(ev.detail ?? ev.policy_reason ?? 'Blocked outside LLM authority.')}
                      </p>
                    </li>
                  ))}
                </ul>
              </section>
            ) : null}

            {/* Pending Approval Cards */}
            {(result.pending_approvals?.length ?? 0) > 0 ? (
              <section className="rounded-xl border border-amber-500/30 bg-[#0d1424] p-5">
                <h2 className="mb-3 text-base font-semibold text-amber-200">
                  Proposed Actions Requiring Human Approval ({result.pending_approvals?.length})
                </h2>
                <div className="space-y-3">
                  {result.pending_approvals?.map((ap) => (
                    <div
                      key={ap.id}
                      className="rounded-xl border border-slate-800 bg-slate-950/70 p-4"
                    >
                      <div className="flex flex-wrap items-start justify-between gap-3">
                        <div>
                          <div className="flex items-center gap-2">
                            <span className="text-sm font-semibold text-slate-100">{ap.reason}</span>
                            <Badge>{ap.risk_level}</Badge>
                          </div>
                          <p className="mt-1 text-xs text-slate-400">
                            Agent: <code>{ap.requesting_agent}</code> &bull; Resource: <code>{ap.target_resource}</code> &bull; Impact: {ap.potential_impact}
                          </p>
                        </div>
                        <div className="flex flex-wrap gap-2">
                          <button
                            type="button"
                            onClick={() => handleApprove(ap.id)}
                            className="inline-flex items-center gap-1 rounded-lg bg-emerald-600 px-3 py-1.5 text-xs font-medium text-white hover:bg-emerald-500"
                          >
                            <CheckCircle2 size={14} /> Approve &amp; Verify
                          </button>
                          <button
                            type="button"
                            onClick={() => setEditingApproval(ap)}
                            className="rounded-lg border border-slate-700 px-3 py-1.5 text-xs text-slate-200 hover:bg-slate-800"
                          >
                            Edit
                          </button>
                          <button
                            type="button"
                            onClick={() => handleReject(ap.id)}
                            className="inline-flex items-center gap-1 rounded-lg border border-rose-500/40 px-3 py-1.5 text-xs text-rose-300 hover:bg-rose-500/15"
                          >
                            <XCircle size={14} /> Reject
                          </button>
                        </div>
                      </div>
                    </div>
                  ))}
                </div>
              </section>
            ) : null}

            {/* Specialist Agent Execution Pipeline */}
            <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5">
              <h2 className="mb-3 flex items-center gap-2 text-base font-semibold text-slate-100">
                <Bot size={16} className="text-blue-400" /> Specialist Agent Findings ({result.agent_results.length})
              </h2>
              <div className="grid grid-cols-1 gap-3 md:grid-cols-2">
                {result.agent_results.map((ag) => (
                  <article
                    key={ag.agent_id}
                    className="rounded-lg border border-slate-800 bg-slate-950/60 p-4 text-xs"
                  >
                    <div className="flex items-center justify-between gap-2">
                      <h3 className="font-semibold text-slate-100">{ag.agent_name}</h3>
                      <Badge tone="green">{ag.status}</Badge>
                    </div>
                    <p className="mt-1.5 text-slate-300">{ag.summary}</p>
                    <div className="mt-2 text-[11px] text-slate-400">
                      Findings: {ag.findings.length} &bull; Citations: {ag.sources.length}
                    </div>
                  </article>
                ))}
              </div>
            </section>

            {/* Source Citations */}
            {(result.sources?.length ?? 0) > 0 ? (
              <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5">
                <h2 className="mb-3 flex items-center gap-2 text-base font-semibold text-slate-100">
                  <FileText size={16} className="text-slate-400" /> Source Evidence Citations ({result.sources?.length})
                </h2>
                <div className="grid grid-cols-1 gap-2.5 md:grid-cols-2">
                  {result.sources?.map((s) => (
                    <div
                      key={`${s.source_type}-${s.source_id}`}
                      className="rounded-lg border border-slate-800 bg-slate-950/60 p-3 text-xs"
                    >
                      <div className="flex items-center justify-between gap-2">
                        <span className="font-semibold text-blue-300">{s.title}</span>
                        <Badge tone="neutral">{s.source_type}</Badge>
                      </div>
                      <p className="mt-1 text-slate-400">{s.excerpt}</p>
                      <div className="mt-1 font-mono text-[10px] text-slate-500">{s.provenance}</div>
                    </div>
                  ))}
                </div>
              </section>
            ) : null}
          </div>
        ) : null}
      </div>

      <ApprovalEditDialog
        item={editingApproval}
        onClose={() => setEditingApproval(null)}
        onConfirm={async (id, payload, comment) => handleApprove(id, payload, comment)}
      />
    </div>
  );
}
