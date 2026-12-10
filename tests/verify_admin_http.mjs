import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";

const PORT = 3099;
const BASE = `http://127.0.0.1:${PORT}`;
const adminDir = path.resolve(import.meta.dirname, "..", "admin-dashboard");
const tmpDb = path.join(os.tmpdir(), `fitlife360-http-e2e-${Date.now()}.json`);

const nextBin = path.join(adminDir, "node_modules", "next", "dist", "bin", "next");
const server = spawn(process.execPath, [nextBin, "start", "-p", String(PORT), "-H", "127.0.0.1"], {
  cwd: adminDir,
  env: {
    ...process.env,
    NODE_ENV: "development",
    FITLIFE_ADMIN_DB_FILE: tmpDb,
  },
  stdio: ["ignore", "pipe", "pipe"],
});

async function waitForServer() {
  for (let i = 0; i < 40; i++) {
    try {
      const r = await fetch(`${BASE}/login`);
      if (r.ok) return;
    } catch {}
    await new Promise((r) => setTimeout(r, 250));
  }
  throw new Error("Admin Next.js server did not start in time");
}

function extractCookie(res) {
  const raw = res.headers.get("set-cookie");
  assert.ok(raw, "Expected Set-Cookie header");
  return raw.split(";")[0];
}

try {
  await waitForServer();

  // 1. Unauthenticated request must return 401
  const unauth = await fetch(`${BASE}/api/overview`);
  assert.equal(unauth.status, 401);

  // 2. Analyst login + RBAC 403 check on write route
  const analystLogin = await fetch(`${BASE}/api/auth/login`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      email: "analyst@fitlife360.app",
      password: "AnalystPass!2026",
    }),
  });
  assert.equal(analystLogin.status, 200);
  const analystCookie = extractCookie(analystLogin);

  const forbiddenWrite = await fetch(`${BASE}/api/exercises`, {
    method: "POST",
    headers: { "Content-Type": "application/json", Cookie: analystCookie },
    body: JSON.stringify({
      name: "Test Burpees",
      description: "Cardio drill",
      category: "Cardio",
      environment: "home",
      difficulty: "beginner",
      primaryMuscle: "Full Body",
    }),
  });
  assert.equal(forbiddenWrite.status, 403);

  // 3. Super Admin login + full CRUD + biomechanics rule check
  const adminLogin = await fetch(`${BASE}/api/auth/login`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      email: "superadmin@fitlife360.app",
      password: "FitLifeAdmin!2026",
    }),
  });
  assert.equal(adminLogin.status, 200);
  const adminCookie = extractCookie(adminLogin);

  const overview = await fetch(`${BASE}/api/overview`, { headers: { Cookie: adminCookie } });
  assert.equal(overview.status, 200);
  const overviewJson = await overview.json();
  assert.ok(overviewJson.kpis.publishedExercises >= 6);

  const createEx = await fetch(`${BASE}/api/exercises`, {
    method: "POST",
    headers: { "Content-Type": "application/json", Cookie: adminCookie },
    body: JSON.stringify({
      name: "Lunges",
      nameHi: "लंजेस",
      description: "Unilateral lower-body strength movement.",
      category: "Leg Workout",
      environment: "home",
      difficulty: "beginner",
      primaryMuscle: "Quadriceps",
      equipment: ["No Equipment"],
      defaultSets: 3,
      defaultReps: "12 each leg",
    }),
  });
  assert.equal(createEx.status, 201);
  const createdEx = (await createEx.json()).exercise;

  // Verify biomechanics verification gate rejects enabling unverified media
  const badMedia = await fetch(`${BASE}/api/animations`, {
    method: "PATCH",
    headers: { "Content-Type": "application/json", Cookie: adminCookie },
    body: JSON.stringify({ id: "med-1", isEnabled: true }),
  });
  assert.equal(badMedia.status, 400);

  // Clean up created exercise
  const delEx = await fetch(`${BASE}/api/exercises?id=${encodeURIComponent(createdEx.id)}`, {
    method: "DELETE",
    headers: { Cookie: adminCookie },
  });
  assert.equal(delEx.status, 200);

  const foods = await fetch(`${BASE}/api/foods`, { headers: { Cookie: adminCookie } });
  assert.equal(foods.status, 200);
  const foodsJson = await foods.json();
  assert.ok(foodsJson.foods.some((f) => f.name.includes("Roti")));

  console.log("HTTP E2E Verification PASSED (Auth 401, RBAC 403, CRUD, Biomechanics Guard, Foods)");
} finally {
  server.kill("SIGTERM");
  if (fs.existsSync(tmpDb)) fs.unlinkSync(tmpDb);
}
