BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "pai_github_connection" (
    "id" bigserial PRIMARY KEY,
    "organizationId" text NOT NULL,
    "githubUsername" text NOT NULL,
    "hasToken" boolean NOT NULL,
    "tokenPreview" text NOT NULL,
    "repoCount" bigint NOT NULL,
    "publicRepoCount" bigint NOT NULL,
    "privateRepoCount" bigint NOT NULL,
    "totalOpenIssues" bigint NOT NULL,
    "totalOpenPrs" bigint NOT NULL,
    "failingCiCount" bigint NOT NULL,
    "securityFindingsCount" bigint NOT NULL,
    "lastSyncedAtIso" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "pai_gh_conn_org_idx" ON "pai_github_connection" USING btree ("organizationId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "pai_github_credential" (
    "id" bigserial PRIMARY KEY,
    "organizationId" text NOT NULL,
    "githubUsername" text NOT NULL,
    "personalAccessToken" text NOT NULL,
    "updatedAtIso" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "pai_gh_cred_org_idx" ON "pai_github_credential" USING btree ("organizationId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "pai_github_repo" (
    "id" bigserial PRIMARY KEY,
    "organizationId" text NOT NULL,
    "fullName" text NOT NULL,
    "name" text NOT NULL,
    "isPrivate" boolean NOT NULL,
    "defaultBranch" text NOT NULL,
    "primaryLanguage" text NOT NULL,
    "starsCount" bigint NOT NULL,
    "openIssuesCount" bigint NOT NULL,
    "openPrsCount" bigint NOT NULL,
    "latestCommitSha" text NOT NULL,
    "latestCommitMessage" text NOT NULL,
    "latestCommitAtIso" text NOT NULL,
    "latestCiStatus" text NOT NULL,
    "branchProtected" boolean NOT NULL,
    "hasSecurityPolicy" boolean NOT NULL,
    "dependabotOpenCount" bigint NOT NULL,
    "secretAlertCount" bigint NOT NULL,
    "exposedSensitiveFiles" text NOT NULL,
    "securityScore" bigint NOT NULL,
    "securitySummary" text NOT NULL,
    "htmlUrl" text NOT NULL,
    "pushedAtIso" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "pai_gh_repo_org_full_idx" ON "pai_github_repo" USING btree ("organizationId", "fullName");


--
-- MIGRATION VERSION FOR pai
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('pai', '20270101143701562', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20270101143701562', "timestamp" = now();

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
