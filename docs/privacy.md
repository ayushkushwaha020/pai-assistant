# Privacy & Data Isolation Policy

1. **Enforced Local-Only Inference:** When `PAI_LOCAL_ONLY_MODE=true` (default), `OLLAMA_NO_CLOUD=1` is set, remote inference endpoints are rejected by `ensure_loopback_url()`, and `:cloud` model tags fail with HTTP `403`.
2. **External Integration Transparency:** Local inference does not imply cloud workspace APIs are offline when live mode is configured. In this prototype, Google Workspace (Gmail, Drive, Docs, Sheets, Calendar) defaults to `SYNTHETIC_TEST` mode with zero outbound network transmission. When live OAuth or RSS is enabled (`local_only_mode=false`), integrations clearly indicate internet requirements.
3. **Personal vs. Organizational Memory Separation:** Personal notes, reminders, and `PERSONAL` documents are stored separately (`share_with_org_memory=false`) and excluded from `org-nova-commerce` organizational memory queries.
4. **Organization Tenant Isolation:** All business tables carry `organization_id`. Authenticated sessions verify `OrganizationMember` records before returning or mutating any row.
5. **Restricted Document Clearance:** Documents classified `RESTRICTED` (`DOC-002`) are hidden from workspace search and agent context unless explicit clearance is authorized.
6. **User Retention & Deletion:** Memory records carry creation/update timestamps, source metadata, retention days (`365` default), and explicit `DELETE /api/v1/memory/{id}` deletion support.
