import { useCallback, useEffect, useState } from 'react';
import { AppShell } from './layouts/AppShell';
import { AuthRequiredError, api } from './services/apiClient';
import { UnlockScreen } from './components/UnlockScreen';
import type { ApprovalItem, NavSectionId, SystemHealth } from './types/api';
import { OverviewPage } from './pages/OverviewPage';
import { CommandCenterPage } from './pages/CommandCenterPage';
import { PersonalAssistantPage, WorkspacePage } from './pages/PersonalWorkspacePages';
import { BusinessOperationsPage } from './pages/BusinessOperationsPage';
import { CyberDefensePage, MarketIntelligencePage } from './pages/CyberMarketPages';
import { AgentsPage, ApprovalsPage } from './pages/AgentsApprovalsPages';
import { EffectProofPage } from './pages/EffectProofPage';
import { MemoryLearningPage, ModelManagerPage } from './pages/MemoryModelPages';
import {
  DevicesPage,
  IntegrationsPage,
  ReportsPage,
  SettingsPage,
} from './pages/PlatformPages';
import { GameZonePage, PortfolioReviewPage } from './pages/PortfolioGamePages';

export function App() {
  const [activeNav, setActiveNav] = useState<NavSectionId>('overview');
  const [health, setHealth] = useState<SystemHealth | null>(null);
  const [pendingApprovalsCount, setPendingApprovalsCount] = useState(0);
  const [backendError, setBackendError] = useState<string | null>(null);
  const [authRequired, setAuthRequired] = useState(false);
  const [reviewTarget, setReviewTarget] = useState<string | null>(null);

  const refreshGlobalState = useCallback(async () => {
    try {
      const h = await api.getHealth();
      setHealth(h);
      setBackendError(null);
      const approvals = await api.request<ApprovalItem[]>('/approvals');
      setPendingApprovalsCount(approvals.filter((a) => a.status === 'PENDING').length);
      setAuthRequired(false);
    } catch (err) {
      if (err instanceof AuthRequiredError) {
        setAuthRequired(true);
        setBackendError(null);
        return;
      }
      setBackendError(
        err instanceof Error
          ? `${err.message}. Start backend at http://127.0.0.1:8742.`
          : 'PAI backend unavailable.'
      );
    }
  }, []);

  useEffect(() => {
    refreshGlobalState();
    const timer = setInterval(refreshGlobalState, 12000);
    return () => clearInterval(timer);
  }, [refreshGlobalState]);

  useEffect(() => {
    document.title = `PAI ASSISTANT — ${activeNav.replace('-', ' ').toUpperCase()}`;
  }, [activeNav]);

  async function toggleEmergencyPause() {
    if (!health) return;
    await api.request('/settings', {
      method: 'PATCH',
      body: JSON.stringify({ emergency_paused: !health.emergency_paused }),
    });
    await refreshGlobalState();
  }

  if (authRequired) {
    return (
      <UnlockScreen
        errorMessage={null}
        keyProtectionMode={health?.key_protection_mode}
        onUnlocked={refreshGlobalState}
      />
    );
  }

  return (
    <AppShell
      activeNav={activeNav}
      onSelectNav={setActiveNav}
      health={health}
      pendingApprovalsCount={pendingApprovalsCount}
      onToggleEmergencyPause={toggleEmergencyPause}
    >
      {backendError ? (
        <div className="mb-4 rounded-xl border border-rose-500/40 bg-rose-500/10 p-4 text-sm text-rose-200">
          {backendError}
        </div>
      ) : null}

      {activeNav === 'overview' && <OverviewPage health={health} onNavigate={setActiveNav} />}
      {activeNav === 'command-center' && (
        <CommandCenterPage onApprovalsChanged={refreshGlobalState} />
      )}
      {activeNav === 'personal' && <PersonalAssistantPage />}
      {activeNav === 'workspace' && <WorkspacePage />}
      {activeNav === 'operations' && (
        <BusinessOperationsPage onApprovalsChanged={refreshGlobalState} />
      )}
      {activeNav === 'cyber-defense' && (
        <CyberDefensePage onApprovalsChanged={refreshGlobalState} />
      )}
      {activeNav === 'market' && <MarketIntelligencePage />}
      {activeNav === 'agents' && <AgentsPage />}
      {activeNav === 'approvals' && <ApprovalsPage onApprovalsChanged={refreshGlobalState} />}
      {activeNav === 'effectproof' && <EffectProofPage />}
      {activeNav === 'memory' && <MemoryLearningPage onApprovalsChanged={refreshGlobalState} />}
      {activeNav === 'models' && <ModelManagerPage />}
      {activeNav === 'integrations' && <IntegrationsPage />}
      {activeNav === 'devices' && <DevicesPage />}
      {activeNav === 'reports' && <ReportsPage />}
      {activeNav === 'settings' && (
        <SettingsPage health={health} onSettingsChanged={refreshGlobalState} />
      )}
      {activeNav === 'projects' && <PortfolioReviewPage initialTarget={reviewTarget} />}
      {activeNav === 'game-zone' && (
        <GameZonePage
          onReviewRepo={(repo) => {
            setReviewTarget(repo);
            setActiveNav('projects');
          }}
        />
      )}
    </AppShell>
  );
}

export default App;
