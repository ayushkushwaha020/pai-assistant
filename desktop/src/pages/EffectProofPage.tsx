import { useEffect, useState } from 'react';
import { RefreshCw, ShieldAlert, ShieldCheck } from 'lucide-react';
import { api } from '../services/apiClient';
import { Badge } from '../components/Badge';
import type { EffectProofReceiptItem } from '../types/api';

export function EffectProofPage() {
  const [data, setData] = useState<{
    receipts: EffectProofReceiptItem[];
    integrity_checks: {
      id: string;
      total_receipts: number;
      valid_receipts: number;
      tampered_receipt_ids: string[];
      chain_intact: boolean;
      checked_at: string;
    }[];
  } | null>(null);
  const [chainReport, setChainReport] = useState<{
    total_receipts: number;
    valid_receipts: number;
    tampered_receipt_ids: string[];
    chain_intact: boolean;
  } | null>(null);
  const [singleCheck, setSingleCheck] = useState<Record<string, unknown> | null>(null);

  async function load() {
    setData(await api.request<typeof data>('/effectproof/receipts'));
  }

  useEffect(() => {
    load();
  }, []);

  async function verifyChain() {
    const res = await api.request<typeof chainReport>('/effectproof/verify-chain', {
      method: 'POST',
    });
    setChainReport(res);
    await load();
  }

  async function verifyReceipt(id: string) {
    const res = await api.request<Record<string, unknown>>(`/effectproof/verify/${id}`, {
      method: 'POST',
    });
    setSingleCheck(res);
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-semibold text-slate-100">EffectProof Assurance Engine</h1>
          <p className="mt-1 text-sm text-slate-400">
            Cryptographically signed (Ed25519), SHA-256 hash-chained action evidence verified independently against authoritative system state.
          </p>
        </div>
        <button
          type="button"
          onClick={verifyChain}
          className="inline-flex items-center gap-2 rounded-lg bg-emerald-600 px-4 py-2 text-xs font-semibold text-white hover:bg-emerald-500"
        >
          <ShieldCheck size={15} /> Audit Full Hash Chain
        </button>
      </div>

      {chainReport ? (
        <div
          className={`rounded-xl border p-4 text-sm ${
            chainReport.chain_intact
              ? 'border-emerald-500/40 bg-emerald-500/10 text-emerald-200'
              : 'border-rose-500/40 bg-rose-500/10 text-rose-200'
          }`}
        >
          <div className="flex items-center gap-2 font-semibold">
            {chainReport.chain_intact ? <ShieldCheck size={18} /> : <ShieldAlert size={18} />}
            <span>
              Integrity Audit: {chainReport.valid_receipts}/{chainReport.total_receipts} receipts verified &bull; Chain Intact:{' '}
              {String(chainReport.chain_intact)}
            </span>
          </div>
          {!chainReport.chain_intact ? (
            <p className="mt-1 text-xs">
              Tampered receipt IDs detected: {chainReport.tampered_receipt_ids.join(', ')}
            </p>
          ) : null}
        </div>
      ) : null}

      {singleCheck ? (
        <div className="rounded-xl border border-blue-500/40 bg-blue-500/10 p-4 text-xs text-blue-100">
          <div className="font-semibold">Single Receipt Verification Result</div>
          <pre className="mt-1.5 overflow-auto">{JSON.stringify(singleCheck, null, 2)}</pre>
        </div>
      ) : null}

      {(data?.receipts ?? []).length === 0 ? (
        <div className="rounded-xl border border-slate-800 bg-[#0d1424] p-6 text-sm text-slate-400">
          No EffectProof receipts recorded yet. Approve or trigger a guarded action to generate signed proof.
        </div>
      ) : (
        <div className="space-y-4">
          {data?.receipts.map((r) => (
            <article key={r.id} className="rounded-xl border border-slate-800 bg-[#0d1424] p-5 text-xs">
              <div className="flex flex-wrap items-start justify-between gap-3">
                <div>
                  <div className="flex flex-wrap items-center gap-2">
                    <span className="font-mono text-sm font-semibold text-slate-100">
                      Seq #{r.sequence_number} &bull; {r.target_resource}
                    </span>
                    <Badge>{r.verification_status}</Badge>
                    <Badge tone="violet">Ed25519 Signed</Badge>
                  </div>
                  <p className="mt-1 text-slate-300">{r.verification_notes}</p>
                  <p className="mt-1 text-slate-400">
                    Agent: <code>{r.requesting_agent}</code> v{r.agent_version} &bull; Provenance:{' '}
                    <code>{r.data_provenance}</code> &bull; {r.timestamp}
                  </p>
                </div>
                <button
                  type="button"
                  onClick={() => verifyReceipt(r.id)}
                  className="inline-flex items-center gap-1.5 rounded-lg border border-slate-700 px-3 py-1.5 text-xs text-slate-200 hover:bg-slate-800"
                >
                  <RefreshCw size={12} /> Re-Verify State &amp; Sig
                </button>
              </div>

              <div className="mt-4 grid grid-cols-1 gap-3 md:grid-cols-3">
                <div className="rounded-lg border border-slate-800 bg-slate-950/60 p-3">
                  <div className="font-semibold text-slate-400">Before State</div>
                  <pre className="mt-1 overflow-auto text-[11px] text-slate-300">
                    {JSON.stringify(r.before_state, null, 2)}
                  </pre>
                </div>
                <div className="rounded-lg border border-slate-800 bg-slate-950/60 p-3">
                  <div className="font-semibold text-blue-300">Expected Postcondition</div>
                  <pre className="mt-1 overflow-auto text-[11px] text-slate-300">
                    {JSON.stringify(r.expected_result, null, 2)}
                  </pre>
                </div>
                <div className="rounded-lg border border-slate-800 bg-slate-950/60 p-3">
                  <div className="font-semibold text-emerald-300">Actual Read-Path State</div>
                  <pre className="mt-1 overflow-auto text-[11px] text-slate-300">
                    {JSON.stringify(r.actual_result, null, 2)}
                  </pre>
                </div>
              </div>

              <div className="mt-3 grid grid-cols-1 gap-2 rounded-lg border border-slate-800 bg-slate-950/80 p-3 font-mono text-[10px] text-slate-400 md:grid-cols-2">
                <div className="truncate">Prev Hash: {r.previous_hash}</div>
                <div className="truncate">Evidence SHA-256: {r.evidence_hash}</div>
                <div className="truncate">Chain SHA-256: {r.chain_hash}</div>
                <div className="truncate">Ed25519 Sig: {r.signature_b64}</div>
              </div>
            </article>
          ))}
        </div>
      )}
    </div>
  );
}
