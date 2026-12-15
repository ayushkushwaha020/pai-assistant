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
import { Cpu, Download, Play, Plus, Trash2 } from 'lucide-react';
import { api } from '../services/apiClient';
import { Badge } from '../components/Badge';

export function MemoryLearningPage({
  onApprovalsChanged,
}: {
  onApprovalsChanged: () => void;
}) {
  const [mem, setMem] = useState<{
    records: { id: string; memory_type: string; workspace_scope: string; key: string; content: string; source: string; approved: boolean }[];
    workflow_memory: { id: string; workflow_name: string; pattern_summary: string; success_rate: number }[];
  } | null>(null);
  const [imp, setImp] = useState<{
    proposals: { id: string; subsystem: string; title: string; rationale: string; proposed_version: string; diff_preview: string; isolated_test_report: string; status: string }[];
    skill_versions: { id: string; skill_name: string; version: string; benchmark_delta: string; status: string }[];
  } | null>(null);
  const [newKey, setNewKey] = useState('');
  const [newContent, setNewContent] = useState('');
  const [msg, setMsg] = useState<string | null>(null);

  async function load() {
    const [m, i] = await Promise.all([
      api.request<typeof mem>('/memory'),
      api.request<typeof imp>('/improvements'),
    ]);
    setMem(m);
    setImp(i);
  }

  useEffect(() => {
    load();
  }, []);

  async function addMemory(e: React.FormEvent) {
    e.preventDefault();
    if (!newKey.trim() || !newContent.trim()) return;
    await api.request('/memory', {
      method: 'POST',
      body: JSON.stringify({ key: newKey, content: newContent, memory_type: 'ORG', workspace_scope: 'BUSINESS' }),
    });
    setNewKey('');
    setNewContent('');
    await load();
  }

  async function triggerSelfImprove() {
    const res = await api.request<{ summary: string }>('/agents/self_improvement/run', {
      method: 'POST',
      body: JSON.stringify({ instruction: 'Review supplier follow-up workflow and queue tested skill v1.1.0 for approval.' }),
    });
    setMsg(res.summary);
    await load();
    onApprovalsChanged();
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-semibold text-slate-100">Memory &amp; Self-Improvement</h1>
          <p className="mt-1 text-sm text-slate-400">
            Approved organizational memory, versioned skills, and isolated test evaluations (protected security rules immutable).
          </p>
        </div>
        <button
          type="button"
          onClick={triggerSelfImprove}
          className="inline-flex items-center gap-2 rounded-lg bg-violet-600 px-4 py-2 text-xs font-semibold text-white hover:bg-violet-500"
        >
          <Play size={14} /> Propose Tested Skill v1.1.0
        </button>
      </div>

      {msg ? (
        <div className="rounded-lg border border-violet-500/40 bg-violet-500/10 p-3 text-xs text-violet-200">
          {msg}
        </div>
      ) : null}

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
        <section className="space-y-3 rounded-xl border border-slate-800 bg-[#0d1424] p-5">
          <h2 className="text-base font-semibold text-slate-100">Approved Business Memory</h2>
          <form onSubmit={addMemory} className="flex flex-col gap-2 rounded-lg border border-slate-800 bg-slate-950/60 p-3">
            <input
              aria-label="Memory key"
              placeholder="Memory key (e.g. supplier_escalation_sla)"
              value={newKey}
              onChange={(e) => setNewKey(e.target.value)}
              className="rounded border border-slate-700 bg-slate-900 px-2.5 py-1.5 text-xs text-slate-100"
            />
            <textarea
              aria-label="Memory content"
              rows={2}
              placeholder="Approved business context or preference..."
              value={newContent}
              onChange={(e) => setNewContent(e.target.value)}
              className="rounded border border-slate-700 bg-slate-900 p-2 text-xs text-slate-100"
            />
            <button
              type="submit"
              className="inline-flex w-fit items-center gap-1 rounded bg-blue-600 px-3 py-1.5 text-xs font-medium text-white hover:bg-blue-500"
            >
              <Plus size={13} /> Store Business Memory
            </button>
          </form>

          <ul className="space-y-2 text-xs">
            {(mem?.records ?? []).map((r) => (
              <li key={r.id} className="flex items-start justify-between gap-3 rounded-lg border border-slate-800 bg-slate-950/60 p-3">
                <div>
                  <div className="font-mono font-semibold text-blue-300">{r.key}</div>
                  <p className="mt-1 text-slate-300">{r.content}</p>
                  <div className="mt-1 text-[10px] text-slate-500">Type: {r.memory_type} &bull; Source: {r.source}</div>
                </div>
                <button
                  type="button"
                  aria-label={`Delete memory ${r.key}`}
                  onClick={async () => {
                    await api.request(`/memory/${r.id}`, { method: 'DELETE' });
                    await load();
                  }}
                  className="rounded p-1 text-slate-400 hover:bg-rose-500/15 hover:text-rose-300"
                >
                  <Trash2 size={14} />
                </button>
              </li>
            ))}
          </ul>
        </section>

        <section className="space-y-3 rounded-xl border border-slate-800 bg-[#0d1424] p-5">
          <h2 className="text-base font-semibold text-slate-100">Skill Evolution &amp; Isolated Test Reports</h2>
          {(imp?.proposals ?? []).map((p) => (
            <article key={p.id} className="rounded-lg border border-slate-800 bg-slate-950/60 p-4 text-xs">
              <div className="flex items-center justify-between gap-2">
                <span className="font-semibold text-slate-100">{p.title}</span>
                <Badge>{p.status}</Badge>
              </div>
              <p className="mt-1.5 text-slate-400">{p.rationale}</p>
              <pre className="mt-2 rounded border border-slate-800 bg-slate-950 p-2 font-mono text-[11px] text-emerald-300">
                {p.diff_preview}
              </pre>
              <p className="mt-2 text-blue-300">Isolated Eval: {p.isolated_test_report}</p>
            </article>
          ))}

          <h3 className="pt-2 text-xs font-semibold uppercase tracking-wider text-slate-400">
            Active Skill Versions
          </h3>
          {(imp?.skill_versions ?? []).map((s) => (
            <div key={s.id} className="flex items-center justify-between rounded-lg border border-slate-800 bg-slate-950/60 p-3 text-xs">
              <div>
                <span className="font-mono font-semibold text-slate-100">{s.skill_name} v{s.version}</span>
                <div className="text-slate-400">{s.benchmark_delta}</div>
              </div>
              <Badge>{s.status}</Badge>
            </div>
          ))}
        </section>
      </div>
    </div>
  );
}

export function ModelManagerPage() {
  const [data, setData] = useState<{
    runtime: {
      ollama: { available: boolean; endpoint: string; installed_models: string[]; error?: string };
      llama_cpp: { available: boolean; endpoint: string };
      resources: { total_ram_gb: number; available_ram_gb: number; cpu_cores_logical: number; disk_free_gb: number; gpu_note: string };
    };
    local_only_enforced: boolean;
    routing_recommendation: { selected_model: string; installed_locally: boolean; reason: string };
    catalog: {
      id: string;
      family: string;
      version: string;
      size_gb: number;
      quantization: string;
      context_window: number;
      min_ram_gb: number;
      runtime_provider: string;
      license_name: string;
      recommended_tasks: string[];
      is_default: boolean;
      installed: boolean;
    }[];
    benchmarks: { id: string; model_name: string; task_category: string; tokens_per_sec: number; latency_ms: number; quality_score: number }[];
  } | null>(null);
  const [statusMsg, setStatusMsg] = useState<string | null>(null);
  const [busyModel, setBusyModel] = useState<string | null>(null);

  async function load() {
    setData(await api.request<typeof data>('/models'));
  }

  useEffect(() => {
    load();
  }, []);

  async function pullModel(name: string) {
    try {
      setBusyModel(name);
      setStatusMsg(`Pulling ${name} into F:\\.data\\ollama (loopback Ollama)...`);
      await api.request('/models/download', {
        method: 'POST',
        body: JSON.stringify({ model_name: name }),
      });
      setStatusMsg(`Model ${name} installed locally.`);
      await load();
    } catch (err) {
      setStatusMsg(err instanceof Error ? err.message : 'Model pull failed');
    } finally {
      setBusyModel(null);
    }
  }

  async function runBench(name: string) {
    setBusyModel(name);
    const res = await api.request<{ ok: boolean; tokens_per_sec?: number; latency_ms?: number; error?: string }>(
      '/models/benchmark',
      { method: 'POST', body: JSON.stringify({ model_name: name, task_category: 'business_analysis' }) }
    );
    setStatusMsg(
      res.ok
        ? `Benchmark ${name}: ${res.tokens_per_sec} tok/s (${res.latency_ms} ms)`
        : `Benchmark skipped: ${res.error}`
    );
    setBusyModel(null);
    await load();
  }

  const benchChart = (data?.benchmarks ?? []).map((b) => ({
    name: b.model_name,
    tokPerSec: b.tokens_per_sec,
  }));

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-semibold text-slate-100">Local AI Model Manager</h1>
          <p className="mt-1 text-sm text-slate-400">
            Provider-independent local inference manager (Ollama &amp; llama.cpp loopback endpoints, benchmark-driven router).
          </p>
        </div>
        <div className="flex items-center gap-2">
          <Badge tone={data?.runtime.ollama.available ? 'green' : 'amber'}>
            Ollama: {data?.runtime.ollama.available ? 'Connected (127.0.0.1:11434)' : 'Offline'}
          </Badge>
          <Badge tone={data?.local_only_enforced ? 'violet' : 'amber'}>
            {data?.local_only_enforced ? 'OLLAMA_NO_CLOUD=1' : 'Cloud Allowed'}
          </Badge>
        </div>
      </div>

      {statusMsg ? (
        <div className="rounded-lg border border-blue-500/40 bg-blue-500/10 p-3 text-xs text-blue-200">
          {statusMsg}
        </div>
      ) : null}

      {data ? (
        <div className="grid grid-cols-1 gap-4 md:grid-cols-4">
          <div className="rounded-xl border border-slate-800 bg-[#0d1424] p-4 text-xs">
            <div className="text-slate-400">System RAM</div>
            <div className="mt-1 text-lg font-semibold text-slate-100">
              {data.runtime.resources.available_ram_gb} / {data.runtime.resources.total_ram_gb} GB Free
            </div>
          </div>
          <div className="rounded-xl border border-slate-800 bg-[#0d1424] p-4 text-xs">
            <div className="text-slate-400">CPU / Disk (F:)</div>
            <div className="mt-1 text-lg font-semibold text-slate-100">
              {data.runtime.resources.cpu_cores_logical} Threads &bull; {data.runtime.resources.disk_free_gb} GB
            </div>
          </div>
          <div className="rounded-xl border border-slate-800 bg-[#0d1424] p-4 text-xs md:col-span-2">
            <div className="flex items-center gap-1.5 text-slate-400">
              <Cpu size={14} /> Active Task Router Recommendation
            </div>
            <div className="mt-1 font-mono text-sm font-semibold text-blue-300">
              {data.routing_recommendation.selected_model}
            </div>
            <div className="mt-0.5 text-slate-400">{data.routing_recommendation.reason}</div>
          </div>
        </div>
      ) : null}

      <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5">
        <h2 className="mb-3 text-base font-semibold text-slate-100">Model Registry &amp; Compatibility</h2>
        <div className="overflow-x-auto">
          <table className="w-full text-left text-xs">
            <caption className="visually-hidden">Local AI Model Catalog</caption>
            <thead className="border-b border-slate-800 text-slate-400">
              <tr>
                <th scope="col" className="pb-2.5 pr-4">Model</th>
                <th scope="col" className="pb-2.5 pr-4">Size / Quant</th>
                <th scope="col" className="pb-2.5 pr-4">Context / RAM</th>
                <th scope="col" className="pb-2.5 pr-4">License</th>
                <th scope="col" className="pb-2.5 pr-4">Status</th>
                <th scope="col" className="pb-2.5">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-800/70 text-slate-200">
              {(data?.catalog ?? []).map((m) => (
                <tr key={m.id}>
                  <td className="py-3 pr-4">
                    <div className="font-mono font-semibold text-slate-100">{m.id}</div>
                    <div className="text-[11px] text-slate-400">
                      {m.family} ({m.runtime_provider}) {m.is_default ? '• Default' : ''}
                    </div>
                  </td>
                  <td className="py-3 pr-4">{m.size_gb} GB / {m.quantization}</td>
                  <td className="py-3 pr-4">{m.context_window.toLocaleString()} ctx / {m.min_ram_gb} GB RAM</td>
                  <td className="py-3 pr-4">{m.license_name}</td>
                  <td className="py-3 pr-4">
                    <Badge tone={m.installed ? 'green' : 'neutral'}>
                      {m.installed ? 'Installed Locally' : 'Not Installed'}
                    </Badge>
                  </td>
                  <td className="py-3">
                    <div className="flex flex-wrap gap-1.5">
                      {!m.installed && m.runtime_provider === 'ollama' ? (
                        <button
                          type="button"
                          disabled={busyModel === m.id}
                          onClick={() => pullModel(m.id)}
                          className="inline-flex items-center gap-1 rounded bg-blue-600 px-2.5 py-1 text-[11px] text-white hover:bg-blue-500 disabled:opacity-50"
                        >
                          <Download size={12} /> Pull
                        </button>
                      ) : null}
                      {m.installed ? (
                        <button
                          type="button"
                          disabled={busyModel === m.id}
                          onClick={() => runBench(m.id)}
                          className="inline-flex items-center gap-1 rounded bg-emerald-600 px-2.5 py-1 text-[11px] text-white hover:bg-emerald-500 disabled:opacity-50"
                        >
                          <Play size={12} /> Benchmark
                        </button>
                      ) : null}
                      {!m.is_default ? (
                        <button
                          type="button"
                          onClick={async () => {
                            await api.request('/models/default', {
                              method: 'POST',
                              body: JSON.stringify({ model_name: m.id }),
                            });
                            await load();
                          }}
                          className="rounded border border-slate-700 px-2.5 py-1 text-[11px] text-slate-300 hover:bg-slate-800"
                        >
                          Set Default
                        </button>
                      ) : null}
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>

      {benchChart.length > 0 ? (
        <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5">
          <h2 className="mb-3 text-base font-semibold text-slate-100">Measured Inference Throughput (Tokens/sec)</h2>
          <div className="h-48 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={benchChart}>
                <CartesianGrid strokeDasharray="3 3" stroke="#1e293b" />
                <XAxis dataKey="name" stroke="#94a3b8" fontSize={12} />
                <YAxis stroke="#94a3b8" fontSize={12} />
                <Tooltip contentStyle={{ backgroundColor: '#0f172a', borderColor: '#334155', borderRadius: 8 }} />
                <Bar dataKey="tokPerSec" fill="#8b5cf6" radius={[4, 4, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          </div>
        </section>
      ) : null}
    </div>
  );
}
