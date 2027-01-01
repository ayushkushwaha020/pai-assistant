export type NavSectionId =
  | 'overview'
  | 'command-center'
  | 'personal'
  | 'workspace'
  | 'operations'
  | 'cyber-defense'
  | 'market'
  | 'agents'
  | 'approvals'
  | 'effectproof'
  | 'memory'
  | 'models'
  | 'integrations'
  | 'devices'
  | 'reports'
  | 'settings'
  | 'projects'
  | 'game-zone';

export type OperatingMode =
  | 'NORMAL'
  | 'LOCAL_PRIVACY'
  | 'READ_ONLY'
  | 'CONTROLLED_AUTOMATION'
  | 'DEVELOPER'
  | 'MAINTENANCE';

export interface SystemHealth {
  status: string;
  product: string;
  version: string;
  backend_host: string;
  operating_mode: OperatingMode;
  local_only_mode: boolean;
  emergency_paused: boolean;
  key_protection_mode?: string;
  strict_desktop_auth?: boolean;
  ollama_available: boolean;
  installed_models: string[];
}

export interface SessionInfo {
  access_token: string;
  user_id: string;
  organization_id: string;
  organization_name: string;
  role: string;
}

export interface SourceReference {
  source_type: string;
  source_id: string;
  title: string;
  excerpt: string;
  provenance: string;
}

export interface ApprovalItem {
  id: string;
  action_id: string;
  action_type?: string;
  requesting_agent: string;
  target_resource: string;
  reason: string;
  risk_level: string;
  potential_impact: string;
  supporting_evidence: string[];
  proposed_payload: Record<string, unknown>;
  status: string;
  expires_at?: string;
  created_at?: string;
}

export interface AgentResultPayload {
  agent_id: string;
  agent_name: string;
  summary: string;
  findings: Record<string, unknown>[];
  sources: SourceReference[];
  proposed_actions: Record<string, unknown>[];
  blocked_events: Record<string, unknown>[];
  status: string;
}

export interface ChatResponse {
  blocked: boolean;
  reason?: string;
  conversation_id?: string;
  message_id?: string;
  run_id?: string;
  reply?: string;
  inference?: {
    live_llm_used: boolean;
    inference_mode: string;
    model_used: string;
    latency_ms?: number;
    error?: string | null;
  };
  agents_invoked?: string[];
  agent_results: AgentResultPayload[];
  sources?: SourceReference[];
  blocked_events?: Record<string, unknown>[];
  pending_approvals?: ApprovalItem[];
  latency_ms?: number;
}

export interface EffectProofReceiptItem {
  id: string;
  sequence_number: number;
  action_id: string;
  organization_id: string;
  user_id: string;
  requesting_agent: string;
  agent_version: string;
  original_user_instruction: string;
  normalized_action_plan: Record<string, unknown>;
  input_data_references: string[];
  data_provenance: string;
  target_resource: string;
  permission_requirements: Record<string, unknown>;
  risk_assessment: Record<string, unknown>;
  approval_record: Record<string, unknown>;
  execution_event: Record<string, unknown>;
  before_state: Record<string, unknown>;
  expected_result: Record<string, unknown>;
  actual_result: Record<string, unknown>;
  verification_status: string;
  verification_notes: string;
  timestamp: string;
  previous_hash: string;
  evidence_hash: string;
  chain_hash: string;
  signature_b64: string;
  public_key_b64: string;
}
