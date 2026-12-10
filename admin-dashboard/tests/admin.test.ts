import assert from "node:assert/strict";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import test from "node:test";
import {
  hashPassword,
  signSessionToken,
  verifyPassword,
  verifySessionToken,
} from "../src/lib/auth/tokens.ts";
import { ROLE_PERMISSIONS } from "../src/lib/auth/roles.ts";
import { mutateAdminStore, readAdminStore } from "../src/lib/data/store.ts";

const tmpDb = path.join(os.tmpdir(), `fitlife360-test-${Date.now()}.json`);
process.env.FITLIFE_ADMIN_DB_FILE = tmpDb;

test.after(() => {
  if (fs.existsSync(tmpDb)) fs.unlinkSync(tmpDb);
});

test("Password hashing and verification reject wrong passwords", () => {
  const hash = hashPassword("StrongPass!2026");
  assert.equal(verifyPassword("StrongPass!2026", hash), true);
  assert.equal(verifyPassword("WrongPass", hash), false);
});

test("Session tokens validate signature and reject tampering", () => {
  const token = signSessionToken({
    adminId: "adm-1",
    email: "superadmin@fitlife360.app",
    fullName: "Rohan Sharma",
    role: "super_admin",
  });
  const parsed = verifySessionToken(token);
  assert.ok(parsed);
  assert.equal(parsed.role, "super_admin");

  const tampered = `${token.slice(0, -2)}xx`;
  assert.equal(verifySessionToken(tampered), null);
});

test("RBAC matrix enforces role boundaries", () => {
  assert.equal(ROLE_PERMISSIONS.super_admin.includes("admin.manage"), true);
  assert.equal(ROLE_PERMISSIONS.analyst.includes("exercises.write"), false);
  assert.equal(ROLE_PERMISSIONS.fitness_trainer.includes("exercises.write"), true);
  assert.equal(ROLE_PERMISSIONS.fitness_trainer.includes("billing.write"), false);
});

test("Admin store seeds realistic data and records audit logs on mutation", () => {
  const initial = readAdminStore();
  assert.ok(initial.exercises.length >= 6);
  assert.ok(initial.foods.some((f) => f.name.includes("Roti")));
  assert.ok(initial.mediaAssets.every((m) => !m.isEnabled)); // Unverified media disabled by default

  const created = mutateAdminStore(
    (state) => {
      const nextEx = {
        ...state.exercises[0],
        id: "ex-test-99",
        slug: "incline-push-ups",
        name: "Incline Push-Ups",
      };
      return {
        nextState: { ...state, exercises: [nextEx, ...state.exercises] },
        result: nextEx,
      };
    },
    {
      adminEmail: "superadmin@fitlife360.app",
      action: "EXERCISE_CREATED",
      entityType: "exercise",
      entityId: "ex-test-99",
      details: "Test creation",
    }
  );

  assert.equal(created.id, "ex-test-99");
  const updated = readAdminStore();
  assert.ok(updated.exercises.some((e) => e.id === "ex-test-99"));
  assert.equal(updated.auditLogs[0].action, "EXERCISE_CREATED");
});
