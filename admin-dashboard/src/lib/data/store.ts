import fs from "fs";
import path from "path";
import crypto from "crypto";
import { createInitialSeedState } from "./seed.ts";
import type { AdminDatabaseState, AuditLogRecord } from "./types.ts";

const DATA_DIR = path.join(process.cwd(), ".local-data");
const DEFAULT_DB_FILE = path.join(DATA_DIR, "fitlife360-admin.json");

function getDbFilePath(): string {
  return process.env.FITLIFE_ADMIN_DB_FILE || DEFAULT_DB_FILE;
}

export function isSupabaseConfigured(): boolean {
  return Boolean(
    process.env.NEXT_PUBLIC_SUPABASE_URL && process.env.SUPABASE_SERVICE_ROLE_KEY
  );
}

export function readAdminStore(): AdminDatabaseState {
  const filePath = getDbFilePath();
  const dir = path.dirname(filePath);
  if (!fs.existsSync(dir)) {
    fs.mkdirSync(dir, { recursive: true });
  }
  if (!fs.existsSync(filePath)) {
    const initial = createInitialSeedState();
    fs.writeFileSync(filePath, JSON.stringify(initial, null, 2), "utf8");
    return initial;
  }
  const raw = fs.readFileSync(filePath, "utf8");
  return JSON.parse(raw) as AdminDatabaseState;
}

export function writeAdminStore(nextState: AdminDatabaseState): void {
  const filePath = getDbFilePath();
  const dir = path.dirname(filePath);
  if (!fs.existsSync(dir)) {
    fs.mkdirSync(dir, { recursive: true });
  }
  const tmpFile = `${filePath}.tmp`;
  fs.writeFileSync(tmpFile, JSON.stringify(nextState, null, 2), "utf8");
  fs.renameSync(tmpFile, filePath);
}

export function appendAuditLog(
  state: AdminDatabaseState,
  entry: Omit<AuditLogRecord, "id" | "createdAt">
): AdminDatabaseState {
  const log: AuditLogRecord = {
    id: `aud-${crypto.randomUUID().slice(0, 8)}`,
    createdAt: new Date().toISOString(),
    ...entry,
  };
  return {
    ...state,
    auditLogs: [log, ...state.auditLogs].slice(0, 250),
  };
}

export function mutateAdminStore<T>(
  mutator: (state: AdminDatabaseState) => { nextState: AdminDatabaseState; result: T },
  audit?: Omit<AuditLogRecord, "id" | "createdAt">
): T {
  const current = readAdminStore();
  const { nextState, result } = mutator(current);
  const finalState = audit ? appendAuditLog(nextState, audit) : nextState;
  writeAdminStore(finalState);
  return result;
}
