import { useEffect, useState } from 'react';
import { Calendar, FileText, FolderLock, Mail, Plus, Shield } from 'lucide-react';
import { api } from '../services/apiClient';
import { Badge } from '../components/Badge';

export function PersonalAssistantPage() {
  const [data, setData] = useState<{
    notes: { id: string; title: string; content: string; share_with_org_memory: boolean; created_at: string }[];
    reminders: { id: string; title: string; due_at: string; status: string }[];
    documents: { id: string; title: string; content: string }[];
  } | null>(null);
  const [noteTitle, setNoteTitle] = useState('');
  const [noteBody, setNoteBody] = useState('');

  async function load() {
    const res = await api.request<typeof data>('/workspace/personal');
    setData(res);
  }

  useEffect(() => {
    load();
  }, []);

  async function addNote(e: React.FormEvent) {
    e.preventDefault();
    if (!noteTitle.trim() || !noteBody.trim()) return;
    await api.request('/workspace/personal/notes', {
      method: 'POST',
      body: JSON.stringify({ title: noteTitle, content: noteBody }),
    });
    setNoteTitle('');
    setNoteBody('');
    await load();
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-semibold text-slate-100">Personal Assistant</h1>
          <p className="mt-1 text-sm text-slate-400">
            Everyday personal notes, reminders, and local documents — strictly isolated from Nova Commerce memory.
          </p>
        </div>
        <Badge tone="violet">
          <Shield size={12} /> Personal Privacy Boundary Active
        </Badge>
      </div>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
        <form onSubmit={addNote} className="space-y-3 rounded-xl border border-slate-800 bg-[#0d1424] p-5">
          <h2 className="text-base font-semibold text-slate-100">Add Private Note</h2>
          <div>
            <label htmlFor="personal-note-title" className="block text-xs text-slate-400">Title</label>
            <input
              id="personal-note-title"
              value={noteTitle}
              onChange={(e) => setNoteTitle(e.target.value)}
              className="mt-1 w-full rounded-lg border border-slate-700 bg-slate-950 px-3 py-2 text-sm text-slate-100"
            />
          </div>
          <div>
            <label htmlFor="personal-note-content" className="block text-xs text-slate-400">Note Content</label>
            <textarea
              id="personal-note-content"
              rows={4}
              value={noteBody}
              onChange={(e) => setNoteBody(e.target.value)}
              className="mt-1 w-full rounded-lg border border-slate-700 bg-slate-950 p-3 text-sm text-slate-100"
            />
          </div>
          <button
            type="submit"
            className="inline-flex items-center gap-1.5 rounded-lg bg-blue-600 px-3 py-2 text-xs font-medium text-white hover:bg-blue-500"
          >
            <Plus size={14} /> Save Private Note
          </button>
        </form>

        <section className="space-y-3 rounded-xl border border-slate-800 bg-[#0d1424] p-5">
          <h2 className="text-base font-semibold text-slate-100">Personal Notes</h2>
          <ul className="space-y-2.5">
            {(data?.notes ?? []).map((n) => (
              <li key={n.id} className="rounded-lg border border-slate-800 bg-slate-950/60 p-3 text-xs">
                <div className="flex items-center justify-between">
                  <span className="font-semibold text-slate-200">{n.title}</span>
                  <Badge tone="neutral">Org Sync: {String(n.share_with_org_memory)}</Badge>
                </div>
                <p className="mt-1 text-slate-400">{n.content}</p>
              </li>
            ))}
          </ul>
        </section>

        <section className="space-y-3 rounded-xl border border-slate-800 bg-[#0d1424] p-5">
          <h2 className="text-base font-semibold text-slate-100">Reminders &amp; Personal Docs</h2>
          <ul className="space-y-2">
            {(data?.reminders ?? []).map((r) => (
              <li key={r.id} className="flex items-center justify-between rounded-lg border border-slate-800 bg-slate-950/60 p-3 text-xs">
                <div>
                  <div className="font-medium text-slate-200">{r.title}</div>
                  <div className="text-[11px] text-slate-500">{r.due_at}</div>
                </div>
                <Badge>{r.status}</Badge>
              </li>
            ))}
          </ul>
          <div className="pt-2">
            <h3 className="text-xs font-semibold uppercase tracking-wider text-slate-400">Isolated Docs</h3>
            {(data?.documents ?? []).map((d) => (
              <div key={d.id} className="mt-2 rounded-lg border border-slate-800 bg-slate-950/60 p-3 text-xs">
                <div className="font-medium text-slate-200">{d.title}</div>
                <p className="mt-1 text-slate-400">{d.content}</p>
              </div>
            ))}
          </div>
        </section>
      </div>
    </div>
  );
}

export function WorkspacePage() {
  const [tab, setTab] = useState<'gmail' | 'drive' | 'docs' | 'sheets' | 'calendar'>('gmail');
  const [data, setData] = useState<{
    emails: {
      id: string;
      from_name: string;
      from_email: string;
      subject: string;
      received_at: string;
      replied: boolean;
      draft_reply: string | null;
      priority: string;
      category: string;
      is_untrusted_injection: boolean;
      body: string;
    }[];
    documents: {
      id: string;
      title: string;
      source: string;
      mime_type: string;
      classification: string;
      injection_flagged: boolean;
      updated_at: string;
      content: string;
    }[];
  } | null>(null);
  const [scopedPreview, setScopedPreview] = useState<string | null>(null);

  useEffect(() => {
    api.request<typeof data>('/workspace/overview').then(setData);
  }, []);

  async function inspectScoped(relPath: string) {
    try {
      const res = await api.request<{ path: string; content: string }>(
        `/workspace/scoped-file?relative_path=${encodeURIComponent(relPath)}`
      );
      setScopedPreview(`${res.path}\n\n${res.content}`);
    } catch (err) {
      setScopedPreview(err instanceof Error ? err.message : 'Access denied');
    }
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-semibold text-slate-100">Workspace Intelligence</h1>
          <p className="mt-1 text-sm text-slate-400">
            Authorized Gmail, Drive, Docs, Sheets, and Calendar intelligence (synthetic test mode active).
          </p>
        </div>
        <Badge tone="blue">Read-Only OAuth Scope Default</Badge>
      </div>

      <div role="tablist" aria-label="Workspace sources" className="flex flex-wrap gap-2 border-b border-slate-800 pb-3">
        {[
          { id: 'gmail', label: 'Gmail', icon: <Mail size={14} /> },
          { id: 'drive', label: 'Drive', icon: <FolderLock size={14} /> },
          { id: 'docs', label: 'Docs', icon: <FileText size={14} /> },
          { id: 'sheets', label: 'Sheets', icon: <FileText size={14} /> },
          { id: 'calendar', label: 'Calendar', icon: <Calendar size={14} /> },
        ].map((t) => (
          <button
            key={t.id}
            role="tab"
            type="button"
            aria-selected={tab === t.id}
            onClick={() => setTab(t.id as typeof tab)}
            className={`inline-flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-xs font-medium ${
              tab === t.id ? 'bg-blue-600 text-white' : 'bg-slate-900 text-slate-300 hover:bg-slate-800'
            }`}
          >
            {t.icon} {t.label}
          </button>
        ))}
      </div>

      {tab === 'gmail' ? (
        <div className="space-y-3">
          {(data?.emails ?? []).map((e) => (
            <article
              key={e.id}
              className={`rounded-xl border p-4 ${
                e.is_untrusted_injection
                  ? 'border-rose-500/40 bg-rose-500/5'
                  : 'border-slate-800 bg-[#0d1424]'
              }`}
            >
              <div className="flex flex-wrap items-center justify-between gap-2">
                <div>
                  <h2 className="text-sm font-semibold text-slate-100">{e.subject}</h2>
                  <p className="text-xs text-slate-400">
                    {e.from_name} &lt;{e.from_email}&gt; &bull; {e.received_at}
                  </p>
                </div>
                <div className="flex items-center gap-2">
                  <Badge>{e.priority}</Badge>
                  <Badge tone={e.replied ? 'green' : 'amber'}>
                    {e.replied ? 'Replied' : 'Unanswered'}
                  </Badge>
                  {e.is_untrusted_injection ? <Badge tone="red">INJECTION QUARANTINED</Badge> : null}
                </div>
              </div>
              <p className="mt-3 whitespace-pre-wrap text-xs text-slate-300">{e.body}</p>
              {e.draft_reply ? (
                <div className="mt-3 rounded-lg border border-blue-500/30 bg-blue-500/10 p-3 text-xs text-blue-100">
                  <div className="font-semibold text-blue-300">Prepared Draft Reply (Requires Approval to Send):</div>
                  <p className="mt-1 whitespace-pre-wrap">{e.draft_reply}</p>
                </div>
              ) : null}
            </article>
          ))}
        </div>
      ) : null}

      {tab === 'drive' || tab === 'docs' ? (
        <div className="space-y-4">
          <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
            {(data?.documents ?? []).map((d) => (
              <article key={d.id} className="rounded-xl border border-slate-800 bg-[#0d1424] p-4 text-xs">
                <div className="flex items-center justify-between gap-2">
                  <h2 className="text-sm font-semibold text-slate-100">{d.title}</h2>
                  <Badge tone={d.injection_flagged ? 'red' : 'blue'}>{d.classification}</Badge>
                </div>
                <p className="mt-2 text-slate-300">{d.content}</p>
                {d.injection_flagged ? (
                  <p className="mt-2 text-rose-300">
                    Embedded untrusted instructions sanitized before LLM/agent context assembly.
                  </p>
                ) : null}
              </article>
            ))}
          </div>
          <div className="rounded-xl border border-slate-800 bg-[#0d1424] p-4">
            <h3 className="text-sm font-semibold text-slate-100">Scoped Local File Gate Test</h3>
            <p className="mt-1 text-xs text-slate-400">
              Verify path-scope enforcement: permitted files inside <code>synthetic_data/</code> succeed while path traversal fails.
            </p>
            <div className="mt-3 flex flex-wrap gap-2">
              <button
                type="button"
                onClick={() => inspectScoped('suppliers/invoices.json')}
                className="rounded-lg bg-slate-800 px-3 py-1.5 text-xs text-slate-200 hover:bg-slate-700"
              >
                Read Permitted invoices.json
              </button>
              <button
                type="button"
                onClick={() => inspectScoped('../../.env')}
                className="rounded-lg border border-rose-500/40 px-3 py-1.5 text-xs text-rose-300 hover:bg-rose-500/15"
              >
                Test Blocked Traversal (../../.env)
              </button>
            </div>
            {scopedPreview ? (
              <pre className="mt-3 max-h-48 overflow-auto rounded-lg border border-slate-800 bg-slate-950 p-3 text-[11px] text-slate-300">
                {scopedPreview}
              </pre>
            ) : null}
          </div>
        </div>
      ) : null}

      {tab === 'sheets' ? (
        <div className="rounded-xl border border-slate-800 bg-[#0d1424] p-5 text-sm text-slate-300">
          Synthetic Google Sheets synchronization routes invoice &amp; SKU telemetry from <code>invoices.json</code> and <code>orders.json</code>. Switch to <strong>Business Operations</strong> for live tabular records.
        </div>
      ) : null}

      {tab === 'calendar' ? (
        <div className="rounded-xl border border-slate-800 bg-[#0d1424] p-5 text-sm text-slate-300">
          Calendar Milestones (Synthetic): Horizon Retail Q4 Launch Deadline — Dec 20, 2026 &bull; Apex Precision Remittance Review — Dec 16, 2026.
        </div>
      ) : null}
    </div>
  );
}
