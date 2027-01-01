import { useEffect, useState } from 'react';
import { ExternalLink, FolderGit2, Gamepad2, RefreshCw, ShieldAlert, Sparkles } from 'lucide-react';
import { api } from '../services/apiClient';
import { Badge } from '../components/Badge';

interface ReviewFactor {
  score: number;
  max: number;
}

interface RepoReview {
  id: string;
  kind: string;
  name: string;
  full_name: string;
  total_score: number;
  grade: string;
  factors: Record<string, ReviewFactor>;
  findings: {
    agent: string;
    file: string;
    line: number;
    severity: string;
    message: string;
    fix: string;
  }[];
  suggestions: string[];
  ai_copilot_notes: string | null;
  reviewed_at: string;
}

interface PortfolioPayload {
  github_connected: boolean;
  github_username: string | null;
  github_repos: {
    full_name: string;
    name: string;
    is_private: boolean;
    primary_language: string;
    latest_ci_status: string;
    open_prs_count: number;
    open_issues_count: number;
    security_score: number;
    security_summary: string;
    html_url: string;
  }[];
  local_projects: {
    id: string;
    name: string;
    local_path: string;
    has_git: boolean;
    manifests: string[];
    has_readme: boolean;
    has_tests: boolean;
    has_ci: boolean;
  }[];
  reviews: Record<string, RepoReview>;
}

export function PortfolioReviewPage({ initialTarget }: { initialTarget?: string | null }) {
  const [portfolio, setPortfolio] = useState<PortfolioPayload | null>(null);
  const [busyId, setBusyId] = useState<string | null>(null);
  const [statusMsg, setStatusMsg] = useState<string | null>(null);
  const [useLlm, setUseLlm] = useState(true);

  async function load() {
    const data = await api.request<PortfolioPayload>('/projects/portfolio');
    setPortfolio(data);
  }

  useEffect(() => {
    load();
  }, []);

  useEffect(() => {
    if (initialTarget) {
      reviewTarget(initialTarget);
    }
  }, [initialTarget]);

  async function reviewTarget(targetId: string | null) {
    setBusyId(targetId ?? '__ALL__');
    setStatusMsg(null);
    try {
      const res = await api.request<{ reviewed_count: number }>('/projects/review', {
        method: 'POST',
        body: JSON.stringify({
          target_id: targetId,
          use_local_llm: useLlm,
          max_repos: 6,
        }),
      });
      await load();
      setStatusMsg(`PR-CoPilot completed ${res.reviewed_count} repository review(s).`);
    } catch (err) {
      setStatusMsg(err instanceof Error ? err.message : 'PR-CoPilot review failed.');
    } finally {
      setBusyId(null);
    }
  }

  const reviewEntries = Object.values(portfolio?.reviews ?? {}).sort(
    (a, b) => b.total_score - a.total_score
  );

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="flex items-center gap-2 text-2xl font-semibold text-slate-100">
            <FolderGit2 size={22} className="text-violet-400" /> PR-CoPilot Multi-Agent Repo Reviewer
          </h1>
          <p className="mt-1 text-sm text-slate-400">
            Adapted from PR-CoPilot-Agent (Security, Performance, Architecture lenses): reviews local &amp; GitHub repos, rates across 6 weighted factors, and suggests fixes.
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-3">
          <label className="inline-flex items-center gap-2 text-xs text-slate-300">
            <input
              type="checkbox"
              checked={useLlm}
              onChange={(e) => setUseLlm(e.target.checked)}
              className="rounded border-slate-600"
            />
            Include Local Ollama Summary
          </label>
          <button
            type="button"
            disabled={busyId !== null}
            onClick={() => reviewTarget(null)}
            className="inline-flex items-center gap-2 rounded-lg bg-violet-600 px-4 py-2 text-xs font-semibold text-white hover:bg-violet-500 disabled:opacity-50"
          >
            <Sparkles size={14} /> {busyId === '__ALL__' ? 'Reviewing Portfolio...' : 'Review & Rate All Projects'}
          </button>
        </div>
      </div>

      {statusMsg ? (
        <div className="rounded-lg border border-blue-500/40 bg-blue-500/10 px-4 py-2.5 text-xs text-blue-200">
          {statusMsg}
        </div>
      ) : null}

      {/* Rated Repositories */}
      {reviewEntries.length > 0 ? (
        <section className="space-y-4">
          <h2 className="text-base font-semibold text-slate-100">
            PR-CoPilot Multi-Factor Ratings ({reviewEntries.length})
          </h2>
          {reviewEntries.map((rv) => (
            <article key={rv.id} className="rounded-xl border border-slate-800 bg-[#0d1424] p-5 text-xs">
              <div className="flex flex-wrap items-center justify-between gap-3">
                <div>
                  <div className="flex items-center gap-2">
                    <span className="text-base font-semibold text-slate-100">{rv.name}</span>
                    <Badge tone="blue">{rv.kind}</Badge>
                    <Badge tone={rv.total_score >= 80 ? 'green' : rv.total_score >= 60 ? 'amber' : 'red'}>
                      Grade {rv.grade} &bull; {rv.total_score}/100
                    </Badge>
                  </div>
                  <div className="mt-1 font-mono text-[11px] text-slate-400">{rv.full_name}</div>
                </div>
                <button
                  type="button"
                  disabled={busyId !== null}
                  onClick={() => reviewTarget(rv.id)}
                  className="inline-flex items-center gap-1 rounded-lg border border-slate-700 px-3 py-1.5 text-slate-200 hover:bg-slate-800"
                >
                  <RefreshCw size={12} /> Re-review
                </button>
              </div>

              <div className="mt-4 grid grid-cols-2 gap-2 md:grid-cols-6">
                {Object.entries(rv.factors).map(([k, val]) => (
                  <div key={k} className="rounded-lg border border-slate-800 bg-slate-950/70 p-2.5">
                    <div className="text-[10px] uppercase text-slate-400">{k.replace('_', ' ')}</div>
                    <div className="mt-1 text-sm font-semibold text-slate-100">
                      {val.score} / {val.max}
                    </div>
                  </div>
                ))}
              </div>

              {rv.ai_copilot_notes ? (
                <div className="mt-3 rounded-lg border border-violet-500/30 bg-violet-500/10 p-3 text-slate-200">
                  <div className="mb-1 font-semibold text-violet-300">PR-CoPilot AI Notes (Ollama)</div>
                  <p className="whitespace-pre-wrap text-xs">{rv.ai_copilot_notes}</p>
                </div>
              ) : null}

              {rv.findings.length > 0 ? (
                <div className="mt-3 space-y-1.5">
                  <div className="font-semibold text-slate-200">
                    Agent Findings ({rv.findings.length})
                  </div>
                  {rv.findings.slice(0, 6).map((f, idx) => (
                    <div key={idx} className="rounded border border-slate-800 bg-slate-950/50 px-3 py-2">
                      <span className="mr-2 font-semibold uppercase text-amber-300">
                        [{f.agent} • {f.severity}]
                      </span>
                      <code className="text-slate-300">
                        {f.file}:{f.line}
                      </code>{' '}
                      — {f.message}{' '}
                      <span className="text-emerald-300">Fix: {f.fix}</span>
                    </div>
                  ))}
                </div>
              ) : null}

              {rv.suggestions.length > 0 ? (
                <div className="mt-3">
                  <div className="mb-1 font-semibold text-slate-200">Suggested Improvements</div>
                  <ul className="list-disc space-y-1 pl-5 text-slate-300">
                    {rv.suggestions.map((s, idx) => (
                      <li key={idx}>{s}</li>
                    ))}
                  </ul>
                </div>
              ) : null}
            </article>
          ))}
        </section>
      ) : null}

      {/* Discovered Portfolio Lists */}
      <div className="grid grid-cols-1 gap-4 lg:grid-cols-2">
        <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5 text-xs">
          <h2 className="mb-3 text-base font-semibold text-slate-100">
            GitHub Repositories ({portfolio?.github_repos.length ?? 0})
          </h2>
          {!portfolio?.github_connected ? (
            <p className="text-slate-400">
              Connect GitHub under <strong>Integrations</strong> (1-click `gh` login, GitHub OAuth, or PAT) to load and rate all your repositories.
            </p>
          ) : (
            <div className="space-y-2">
              {portfolio.github_repos.map((r) => (
                <div key={r.full_name} className="flex items-center justify-between gap-2 rounded-lg border border-slate-800 bg-slate-950/60 p-3">
                  <div>
                    <div className="font-semibold text-slate-100">{r.full_name}</div>
                    <div className="text-slate-400">
                      {r.primary_language} &bull; CI: {r.latest_ci_status} &bull; Score: {r.security_score}/100
                    </div>
                  </div>
                  <button
                    type="button"
                    disabled={busyId !== null}
                    onClick={() => reviewTarget(r.full_name)}
                    className="rounded-lg bg-blue-600 px-3 py-1.5 font-semibold text-white hover:bg-blue-500 disabled:opacity-50"
                  >
                    {busyId === r.full_name ? 'Reviewing...' : 'Review'}
                  </button>
                </div>
              ))}
            </div>
          )}
        </section>

        <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5 text-xs">
          <h2 className="mb-3 text-base font-semibold text-slate-100">
            Local F:\ Workspace Projects ({portfolio?.local_projects.length ?? 0})
          </h2>
          <div className="space-y-2">
            {(portfolio?.local_projects ?? []).map((p) => (
              <div key={p.id} className="flex items-center justify-between gap-2 rounded-lg border border-slate-800 bg-slate-950/60 p-3">
                <div>
                  <div className="font-semibold text-slate-100">{p.name}</div>
                  <div className="text-slate-400">
                    {p.manifests.join(', ') || 'Source dir'} &bull; Tests: {p.has_tests ? 'Yes' : 'No'} &bull; CI: {p.has_ci ? 'Yes' : 'No'}
                  </div>
                </div>
                <button
                  type="button"
                  disabled={busyId !== null}
                  onClick={() => reviewTarget(p.id)}
                  className="rounded-lg border border-violet-500/40 px-3 py-1.5 font-semibold text-violet-200 hover:bg-violet-500/20 disabled:opacity-50"
                >
                  {busyId === p.id ? 'Scanning...' : 'Rate Repo'}
                </button>
              </div>
            ))}
          </div>
        </section>
      </div>
    </div>
  );
}

export function GameZonePage({
  onReviewRepo,
}: {
  onReviewRepo: (repoTarget: string) => void;
}) {
  const [catalog, setCatalog] = useState<{
    portal_name: string;
    portal_url: string;
    portal_repo_url: string;
    local_portal_path: string | null;
    portal_live_state: string;
    source_used: string;
    iframe_note: string;
    local_only_mode: boolean;
    games: {
      id: string;
      title: string;
      category: string;
      biome: string;
      description: string;
      play_url: string;
      repo_url: string;
      theme: string;
      status: string;
      highlights: string[];
      local_path: string | null;
      live_state: string;
    }[];
  } | null>(null);
  const [pinging, setPinging] = useState(false);

  async function loadCatalog(checkLive: boolean) {
    setPinging(checkLive);
    try {
      const data = await api.request<typeof catalog>(`/games/ayu-games?check_live=${checkLive}`);
      setCatalog(data);
    } finally {
      setPinging(false);
    }
  }

  useEffect(() => {
    loadCatalog(false);
  }, []);

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="flex items-center gap-2 text-2xl font-semibold text-slate-100">
            <Gamepad2 size={22} className="text-emerald-400" /> Game Zone &bull; AYU.GAMES
          </h1>
          <p className="mt-1 text-sm text-slate-400">
            Connected directly to your <strong>AYU.GAMES / RIFT</strong> portal &amp; local workspace worlds.
          </p>
        </div>
        <div className="flex flex-wrap gap-2">
          <button
            type="button"
            disabled={pinging}
            onClick={() => loadCatalog(true)}
            className="inline-flex items-center gap-1.5 rounded-lg border border-slate-700 px-3 py-2 text-xs text-slate-200 hover:bg-slate-800"
          >
            <RefreshCw size={14} /> {pinging ? 'Checking Render...' : 'Ping Live Servers'}
          </button>
          {catalog?.portal_url ? (
            <a
              href={catalog.portal_url}
              target="_blank"
              rel="noreferrer"
              className="inline-flex items-center gap-1.5 rounded-lg bg-emerald-600 px-4 py-2 text-xs font-semibold text-white hover:bg-emerald-500"
            >
              <ExternalLink size={14} /> Open AYU.GAMES Portal
            </a>
          ) : null}
        </div>
      </div>

      {catalog ? (
        <section className="rounded-xl border border-emerald-500/30 bg-[#0d1424] p-4 text-xs text-slate-300">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <div>
              <strong>{catalog.portal_name}</strong> &bull; Source: <code>{catalog.source_used}</code>
              {catalog.local_portal_path ? (
                <span> &bull; Local: <code>{catalog.local_portal_path}</code></span>
              ) : null}
            </div>
            <Badge tone={catalog.portal_live_state === 'ONLINE' ? 'green' : 'blue'}>
              Portal: {catalog.portal_live_state}
            </Badge>
          </div>
          <p className="mt-1.5 text-[11px] text-slate-400">
            <ShieldAlert size={12} className="mr-1 inline text-amber-400" />
            {catalog.iframe_note}
          </p>
        </section>
      ) : null}

      <div className="grid grid-cols-1 gap-4 md:grid-cols-2 lg:grid-cols-3">
        {(catalog?.games ?? []).map((g) => {
          const repoSlug = g.repo_url.replace('https://github.com/', '');
          return (
            <article key={g.id} className="flex flex-col justify-between rounded-xl border border-slate-800 bg-[#0d1424] p-5 text-xs">
              <div>
                <div className="flex items-center justify-between gap-2">
                  <Badge tone="blue">{g.category}</Badge>
                  <Badge tone={g.live_state === 'ONLINE' ? 'green' : 'amber'}>{g.live_state !== 'NOT_CHECKED' ? g.live_state : g.status}</Badge>
                </div>
                <h2 className="mt-3 text-lg font-semibold text-slate-100">{g.title}</h2>
                <p className="mt-1 text-slate-400">{g.description}</p>
                <div className="mt-3 flex flex-wrap gap-1.5">
                  {g.highlights.map((h) => (
                    <span key={h} className="rounded bg-slate-900 px-2 py-0.5 text-[11px] text-slate-300">
                      {h}
                    </span>
                  ))}
                </div>
                {g.local_path ? (
                  <div className="mt-2 truncate font-mono text-[10px] text-slate-500">
                    Local: {g.local_path}
                  </div>
                ) : null}
              </div>

              <div className="mt-4 flex flex-wrap gap-2 border-t border-slate-800 pt-3">
                <a
                  href={g.play_url}
                  target="_blank"
                  rel="noreferrer"
                  className="inline-flex flex-1 items-center justify-center gap-1 rounded-lg bg-emerald-600 px-3 py-2 font-semibold text-white hover:bg-emerald-500"
                >
                  <ExternalLink size={13} /> Play Now
                </a>
                <button
                  type="button"
                  onClick={() => onReviewRepo(repoSlug)}
                  className="inline-flex items-center gap-1 rounded-lg border border-violet-500/40 px-3 py-2 font-semibold text-violet-200 hover:bg-violet-500/20"
                >
                  <Sparkles size={13} /> PR-CoPilot
                </button>
              </div>
            </article>
          );
        })}
      </div>
    </div>
  );
}
