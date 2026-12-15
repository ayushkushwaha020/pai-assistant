# PAI ASSISTANT — Shared API v1 Contract

Base URL: `http://127.0.0.1:8742/api/v1`

- Auth: `Authorization: Bearer <HMAC-SHA256-session-token>`
- Tenant Scope: Every protected response is filtered strictly by `claims.organization_id`.
- Mobile Companion Scope: Mobile tokens (`token_type="mobile"`) are rejected (`403`) on desktop-only administrative endpoints (`/models/download`, `/models/default`, `/devices/pair/init`, `/devices/revoke`, `/workspace/scoped-file`, and operating mode patches).
- EffectProof Statuses: `PENDING`, `APPROVED`, `REJECTED`, `EXECUTING`, `SUCCEEDED`, `FAILED`, `VERIFIED`, `DISCREPANCY_DETECTED`, `VERIFICATION_UNAVAILABLE`, `REQUIRES_REVIEW`.
