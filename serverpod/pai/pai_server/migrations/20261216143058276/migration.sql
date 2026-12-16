BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "pai_approval_item" (
    "id" bigserial PRIMARY KEY,
    "externalId" text NOT NULL,
    "organizationId" text NOT NULL,
    "requestingAgent" text NOT NULL,
    "actionType" text NOT NULL,
    "targetResource" text NOT NULL,
    "reason" text NOT NULL,
    "riskLevel" text NOT NULL,
    "potentialImpact" text NOT NULL,
    "status" text NOT NULL,
    "mobileDecision" text,
    "decidedBy" text,
    "syncedBackToDesktop" boolean NOT NULL,
    "createdAtIso" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "pai_approval_ext_idx" ON "pai_approval_item" USING btree ("externalId");
CREATE INDEX "pai_approval_org_idx" ON "pai_approval_item" USING btree ("organizationId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "pai_effectproof_receipt" (
    "id" bigserial PRIMARY KEY,
    "externalId" text NOT NULL,
    "sequenceNumber" bigint NOT NULL,
    "organizationId" text NOT NULL,
    "requestingAgent" text NOT NULL,
    "targetResource" text NOT NULL,
    "verificationStatus" text NOT NULL,
    "verificationNotes" text NOT NULL,
    "evidenceHash" text NOT NULL,
    "chainHash" text NOT NULL,
    "signatureB64" text NOT NULL,
    "timestampIso" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "pai_receipt_ext_idx" ON "pai_effectproof_receipt" USING btree ("externalId");
CREATE INDEX "pai_receipt_org_idx" ON "pai_effectproof_receipt" USING btree ("organizationId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "pai_market_alert" (
    "id" bigserial PRIMARY KEY,
    "externalId" text NOT NULL,
    "organizationId" text NOT NULL,
    "competitorName" text NOT NULL,
    "detectedChange" text NOT NULL,
    "confidenceLevel" text NOT NULL,
    "uncertainty" text NOT NULL,
    "suggestedAction" text NOT NULL,
    "sourceUrl" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "pai_mkt_ext_idx" ON "pai_market_alert" USING btree ("externalId");
CREATE INDEX "pai_mkt_org_idx" ON "pai_market_alert" USING btree ("organizationId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "pai_mobile_command" (
    "id" bigserial PRIMARY KEY,
    "organizationId" text NOT NULL,
    "commandType" text NOT NULL,
    "instruction" text NOT NULL,
    "status" text NOT NULL,
    "responseSummary" text,
    "createdAtIso" text NOT NULL
);

-- Indexes
CREATE INDEX "pai_cmd_org_idx" ON "pai_mobile_command" USING btree ("organizationId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "pai_security_alert" (
    "id" bigserial PRIMARY KEY,
    "externalId" text NOT NULL,
    "organizationId" text NOT NULL,
    "eventType" text NOT NULL,
    "severity" text NOT NULL,
    "summary" text NOT NULL,
    "recommendedRemediation" text NOT NULL,
    "timestampIso" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "pai_sec_ext_idx" ON "pai_security_alert" USING btree ("externalId");
CREATE INDEX "pai_sec_org_idx" ON "pai_security_alert" USING btree ("organizationId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "pai_workspace_snapshot" (
    "id" bigserial PRIMARY KEY,
    "organizationId" text NOT NULL,
    "organizationName" text NOT NULL,
    "delayedOrdersCount" bigint NOT NULL,
    "overdueInvoicesCount" bigint NOT NULL,
    "revenueAtRiskUsd" double precision NOT NULL,
    "openSecurityFindings" bigint NOT NULL,
    "activeMarketAlerts" bigint NOT NULL,
    "verifiedReceiptsCount" bigint NOT NULL,
    "effectProofChainIntact" boolean NOT NULL,
    "emergencyPaused" boolean NOT NULL,
    "lastSyncedAtIso" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "pai_snapshot_org_idx" ON "pai_workspace_snapshot" USING btree ("organizationId");


--
-- MIGRATION VERSION FOR pai
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('pai', '20261216143058276', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261216143058276', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
