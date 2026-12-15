import { describe, expect, it } from 'vitest';
import { toneForStatus } from '../components/Badge';
import { NAV_ITEMS } from '../layouts/AppShell';

describe('PAI ASSISTANT Desktop UI invariants', () => {
  it('exposes all 16 required primary navigation sections', () => {
    expect(NAV_ITEMS).toHaveLength(16);
    const labels = NAV_ITEMS.map((item) => item.label);
    expect(labels).toContain('Overview');
    expect(labels).toContain('AI Command Center');
    expect(labels).toContain('Approval Center');
    expect(labels).toContain('EffectProof');
    expect(labels).toContain('Local Model Manager');
    expect(labels).toContain('Device Sync');
  });

  it('maps EffectProof and security statuses to expected semantic tones', () => {
    expect(toneForStatus('VERIFIED')).toBe('green');
    expect(toneForStatus('PENDING')).toBe('amber');
    expect(toneForStatus('DISCREPANCY_DETECTED')).toBe('red');
    expect(toneForStatus('REJECTED')).toBe('red');
  });
});
