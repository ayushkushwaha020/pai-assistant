import React from 'react';

export function StatCard({
  label,
  value,
  subtext,
  accent = 'blue',
  icon,
}: {
  label: string;
  value: string | number;
  subtext?: string;
  accent?: 'blue' | 'green' | 'amber' | 'red' | 'violet';
  icon?: React.ReactNode;
}) {
  const borderAccent: Record<string, string> = {
    blue: 'border-t-blue-500/60',
    green: 'border-t-emerald-500/60',
    amber: 'border-t-amber-500/60',
    red: 'border-t-rose-500/60',
    violet: 'border-t-violet-500/60',
  };

  return (
    <div
      className={`rounded-xl border border-slate-800 border-t-2 ${borderAccent[accent]} bg-[#0d1424] p-4 shadow-sm`}
    >
      <div className="flex items-center justify-between text-xs font-medium uppercase tracking-wider text-slate-400">
        <span>{label}</span>
        {icon ? <span className="text-slate-400">{icon}</span> : null}
      </div>
      <div className="mt-2 text-2xl font-semibold text-slate-100 tabular-nums">{value}</div>
      {subtext ? <p className="mt-1 text-xs text-slate-400">{subtext}</p> : null}
    </div>
  );
}
