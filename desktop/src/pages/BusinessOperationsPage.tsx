import { useEffect, useState } from 'react';
import { Send } from 'lucide-react';
import { api } from '../services/apiClient';
import { Badge } from '../components/Badge';

interface OpsOverview {
  suppliers: {
    id: string;
    name: string;
    contact_email: string;
    category: string;
    payment_terms: string;
    bank_account_last4: string;
    status: string;
    last_followup_at: string | null;
  }[];
  invoices: {
    id: string;
    supplier_id: string;
    supplier_name: string;
    amount_usd: number;
    due_date: string;
    days_overdue: number;
    status: string;
    linked_order_id: string;
    summary: string;
  }[];
  orders: {
    id: string;
    customer_name: string;
    sku: string;
    quantity: number;
    order_value_usd: number;
    promised_ship_date: string;
    status: string;
    customer_notified: boolean;
  }[];
  tasks: { id: string; title: string; owner_agent: string; priority: string; status: string; linked_resource: string }[];
  workflows: { id: string; name: string; description: string; active_version: string; status: string }[];
}

export function BusinessOperationsPage({
  onApprovalsChanged,
}: {
  onApprovalsChanged: () => void;
}) {
  const [ops, setOps] = useState<OpsOverview | null>(null);
  const [notice, setNotice] = useState<string | null>(null);

  async function load() {
    setOps(await api.request<OpsOverview>('/operations/overview'));
  }

  useEffect(() => {
    load();
  }, []);

  async function runOpsAgent() {
    const res = await api.request<{ summary: string }>('/agents/autonomous_operations/run', {
      method: 'POST',
      body: JSON.stringify({ instruction: 'Identify overdue invoices and delayed orders and prepare follow-ups.' }),
    });
    setNotice(res.summary);
    await load();
    onApprovalsChanged();
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-semibold text-slate-100">Business Operations</h1>
          <p className="mt-1 text-sm text-slate-400">
            Suppliers, invoices, customer orders, tasks, and deterministic workflow state for Nova Commerce.
          </p>
        </div>
        <button
          type="button"
          onClick={runOpsAgent}
          className="inline-flex items-center gap-2 rounded-lg bg-blue-600 px-4 py-2 text-xs font-semibold text-white hover:bg-blue-500"
        >
          <Send size={14} /> Prepare Follow-Ups (Queue Approval)
        </button>
      </div>

      {notice ? (
        <div className="rounded-lg border border-blue-500/40 bg-blue-500/10 p-3 text-xs text-blue-200">
          {notice}
        </div>
      ) : null}

      {/* Invoices Table */}
      <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5">
        <h2 className="mb-3 text-base font-semibold text-slate-100">Supplier Invoices</h2>
        <div className="overflow-x-auto">
          <table className="w-full text-left text-xs">
            <caption className="visually-hidden">Nova Commerce supplier invoices</caption>
            <thead className="border-b border-slate-800 text-slate-400">
              <tr>
                <th scope="col" className="pb-2.5 pr-4">Invoice</th>
                <th scope="col" className="pb-2.5 pr-4">Supplier</th>
                <th scope="col" className="pb-2.5 pr-4">Amount</th>
                <th scope="col" className="pb-2.5 pr-4">Due Date</th>
                <th scope="col" className="pb-2.5 pr-4">Linked Order</th>
                <th scope="col" className="pb-2.5">Status</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-800/70 text-slate-200">
              {(ops?.invoices ?? []).map((inv) => (
                <tr key={inv.id}>
                  <td className="py-2.5 pr-4 font-mono">{inv.id}</td>
                  <td className="py-2.5 pr-4">{inv.supplier_name}</td>
                  <td className="py-2.5 pr-4 tabular-nums">${inv.amount_usd.toLocaleString()}</td>
                  <td className="py-2.5 pr-4">{inv.due_date}</td>
                  <td className="py-2.5 pr-4 font-mono text-blue-300">{inv.linked_order_id}</td>
                  <td className="py-2.5">
                    <Badge>{inv.status}</Badge>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>

      {/* Customer Orders Table */}
      <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5">
        <h2 className="mb-3 text-base font-semibold text-slate-100">Customer Orders</h2>
        <div className="overflow-x-auto">
          <table className="w-full text-left text-xs">
            <caption className="visually-hidden">Nova Commerce customer orders</caption>
            <thead className="border-b border-slate-800 text-slate-400">
              <tr>
                <th scope="col" className="pb-2.5 pr-4">Order ID</th>
                <th scope="col" className="pb-2.5 pr-4">Customer</th>
                <th scope="col" className="pb-2.5 pr-4">SKU &amp; Qty</th>
                <th scope="col" className="pb-2.5 pr-4">Value</th>
                <th scope="col" className="pb-2.5 pr-4">Notified</th>
                <th scope="col" className="pb-2.5">Status</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-800/70 text-slate-200">
              {(ops?.orders ?? []).map((o) => (
                <tr key={o.id}>
                  <td className="py-2.5 pr-4 font-mono">{o.id}</td>
                  <td className="py-2.5 pr-4">{o.customer_name}</td>
                  <td className="py-2.5 pr-4">{o.quantity}x {o.sku}</td>
                  <td className="py-2.5 pr-4 tabular-nums">${o.order_value_usd.toLocaleString()}</td>
                  <td className="py-2.5 pr-4">
                    <Badge tone={o.customer_notified ? 'green' : 'amber'}>
                      {o.customer_notified ? 'Notified' : 'Pending'}
                    </Badge>
                  </td>
                  <td className="py-2.5"><Badge>{o.status}</Badge></td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>

      {/* Suppliers */}
      <section className="rounded-xl border border-slate-800 bg-[#0d1424] p-5">
        <h2 className="mb-3 text-base font-semibold text-slate-100">Verified Suppliers</h2>
        <div className="grid grid-cols-1 gap-3 md:grid-cols-3">
          {(ops?.suppliers ?? []).map((s) => (
            <div key={s.id} className="rounded-lg border border-slate-800 bg-slate-950/60 p-4 text-xs">
              <div className="flex items-center justify-between">
                <span className="font-semibold text-slate-100">{s.name}</span>
                <Badge>{s.status}</Badge>
              </div>
              <div className="mt-1 text-slate-400">{s.contact_email}</div>
              <div className="mt-2 text-slate-500">
                Terms: {s.payment_terms} &bull; Acct: ****{s.bank_account_last4}
              </div>
              {s.last_followup_at ? (
                <div className="mt-1.5 text-emerald-300">
                  Last follow-up: {new Date(s.last_followup_at).toLocaleString()}
                </div>
              ) : null}
            </div>
          ))}
        </div>
      </section>
    </div>
  );
}
