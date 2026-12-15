import { useEffect, useRef, useState } from 'react';
import type { ApprovalItem } from '../types/api';
import { Badge } from './Badge';

export function ApprovalEditDialog({
  item,
  onClose,
  onConfirm,
}: {
  item: ApprovalItem | null;
  onClose: () => void;
  onConfirm: (approvalId: string, editedPayload: Record<string, unknown>, comment: string) => Promise<void>;
}) {
  const dialogRef = useRef<HTMLDialogElement>(null);
  const [payloadText, setPayloadText] = useState('');
  const [comment, setComment] = useState('Approved via desktop human review');
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    const dlg = dialogRef.current;
    if (!dlg) return;
    if (item) {
      setPayloadText(JSON.stringify(item.proposed_payload ?? {}, null, 2));
      setError(null);
      if (!dlg.open) {
        dlg.showModal();
      }
    } else if (dlg.open) {
      dlg.close();
    }
  }, [item]);

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    if (!item) return;
    try {
      setBusy(true);
      setError(null);
      const parsed = JSON.parse(payloadText) as Record<string, unknown>;
      await onConfirm(item.id, parsed, comment);
      onClose();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Invalid JSON payload');
    } finally {
      setBusy(false);
    }
  }

  return (
    <dialog
      ref={dialogRef}
      onCancel={onClose}
      aria-labelledby="approval-edit-title"
      className="m-auto w-full max-w-2xl rounded-2xl border border-slate-700 bg-[#0d1424] p-6 text-slate-100 shadow-2xl"
    >
      {item ? (
        <form onSubmit={handleSubmit} className="space-y-4">
          <div className="flex items-start justify-between gap-4">
            <div>
              <h2 id="approval-edit-title" className="text-lg font-semibold text-slate-100">
                Review &amp; Edit Action Payload
              </h2>
              <p className="mt-1 text-xs text-slate-400">
                Target: <code className="text-blue-300">{item.target_resource}</code> &bull; Agent:{' '}
                <code className="text-violet-300">{item.requesting_agent}</code>
              </p>
            </div>
            <Badge>{item.risk_level}</Badge>
          </div>

          <p className="rounded-lg border border-slate-800 bg-slate-950/60 p-3 text-sm text-slate-300">
            {item.reason}
          </p>

          <div>
            <label htmlFor="edited-payload-json" className="block text-xs font-medium text-slate-300">
              Action Payload (JSON)
            </label>
            <textarea
              id="edited-payload-json"
              rows={8}
              value={payloadText}
              onChange={(e) => setPayloadText(e.target.value)}
              className="mt-1.5 w-full rounded-lg border border-slate-700 bg-slate-950 p-3 font-mono text-xs text-slate-100"
            />
          </div>

          <div>
            <label htmlFor="approval-comment" className="block text-xs font-medium text-slate-300">
              Reviewer Audit Note
            </label>
            <input
              id="approval-comment"
              type="text"
              value={comment}
              onChange={(e) => setComment(e.target.value)}
              className="mt-1.5 w-full rounded-lg border border-slate-700 bg-slate-950 px-3 py-2 text-sm text-slate-100"
            />
          </div>

          {error ? (
            <p className="rounded border border-rose-500/40 bg-rose-500/10 px-3 py-2 text-xs text-rose-300">
              {error}
            </p>
          ) : null}

          <div className="flex justify-end gap-2 pt-2">
            <button
              type="button"
              onClick={onClose}
              className="rounded-lg border border-slate-700 px-4 py-2 text-sm text-slate-300 hover:bg-slate-800"
            >
              Cancel
            </button>
            <button
              type="submit"
              disabled={busy}
              className="rounded-lg bg-emerald-600 px-4 py-2 text-sm font-medium text-white hover:bg-emerald-500 disabled:opacity-50"
            >
              {busy ? 'Executing & Verifying...' : 'Approve, Execute & Verify'}
            </button>
          </div>
        </form>
      ) : null}
    </dialog>
  );
}
