import React from 'react';

type Tone = 'green' | 'amber' | 'red' | 'blue' | 'violet' | 'neutral';

const TONE_CLASSES: Record<Tone, string> = {
  green: 'bg-emerald-500/15 text-emerald-300 border-emerald-500/40',
  amber: 'bg-amber-500/15 text-amber-300 border-amber-500/40',
  red: 'bg-rose-500/15 text-rose-300 border-rose-500/40',
  blue: 'bg-blue-500/15 text-blue-300 border-blue-500/40',
  violet: 'bg-violet-500/15 text-violet-300 border-violet-500/40',
  neutral: 'bg-slate-800 text-slate-300 border-slate-700',
};

export function toneForStatus(status: string): Tone {
  const s = status.toUpperCase();
  if (['VERIFIED', 'ACTIVE', 'HEALTHY', 'APPROVED', 'COMPLETED', 'REMEDIATED', 'PASS', 'PAID', 'ON_TRACK', 'CONNECTED_TEST'].includes(s)) {
    return 'green';
  }
  if (['PENDING', 'PENDING_APPROVAL', 'PENDING_REVIEW', 'OVERDUE', 'DELAYED', 'MEDIUM', 'FLAGGED_REVIEW', 'ATTENTION_REQUIRED'].includes(s)) {
    return 'amber';
  }
  if (['REJECTED', 'FAILED', 'DISCREPANCY_DETECTED', 'CRITICAL', 'HIGH', 'REVOKED', 'BLOCKED', 'ALERTING', 'DENIED'].includes(s)) {
    return 'red';
  }
  if (['OLLAMA_LOCAL', 'CONTROLLED_AUTOMATION', 'LOCAL_PRIVACY'].includes(s)) {
    return 'violet';
  }
  return 'blue';
}

export function Badge({
  children,
  tone,
  className = '',
}: {
  children: React.ReactNode;
  tone?: Tone;
  className?: string;
}) {
  const resolved = tone ?? (typeof children === 'string' ? toneForStatus(children) : 'neutral');
  return (
    <span
      className={`inline-flex items-center gap-1 rounded-md border px-2 py-0.5 text-xs font-medium tracking-wide ${TONE_CLASSES[resolved]} ${className}`}
    >
      {children}
    </span>
  );
}
