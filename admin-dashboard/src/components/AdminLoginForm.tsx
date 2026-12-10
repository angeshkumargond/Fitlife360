"use client";

import React, { useState } from "react";
import { useRouter } from "next/navigation";
import { Dumbbell, Lock, Mail, ShieldCheck } from "lucide-react";

export function AdminLoginForm() {
  const router = useRouter();
  const [email, setEmail] = useState("superadmin@fitlife360.app");
  const [password, setPassword] = useState("FitLifeAdmin!2026");
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setLoading(true);
    setError(null);
    try {
      const res = await fetch("/api/auth/login", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ email, password }),
      });
      const data = await res.json();
      if (!res.ok) {
        setError(data.error || "Sign-in failed");
        return;
      }
      router.push("/");
      router.refresh();
    } catch {
      setError("Network error while signing in.");
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="w-full max-w-md rounded-2xl border border-white/10 bg-[#102A43] p-8 shadow-2xl">
      <div className="mb-6 flex items-center gap-3">
        <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-[#16A58A]/20 text-[#16A58A]">
          <Dumbbell className="h-6 w-6" />
        </div>
        <div>
          <h1 className="text-xl font-bold tracking-tight text-white">FITLIFE 360</h1>
          <p className="text-xs text-[#B8C7D9]">Admin Command Center</p>
        </div>
      </div>

      {error && (
        <div className="mb-4 rounded-lg border border-red-400/40 bg-red-500/15 px-3 py-2 text-sm text-red-200">
          {error}
        </div>
      )}

      <form onSubmit={handleSubmit} className="space-y-4">
        <div>
          <label className="mb-1.5 block text-xs font-medium text-[#B8C7D9]">
            Admin Email
          </label>
          <div className="relative">
            <Mail className="pointer-events-none absolute left-3 top-2.5 h-4 w-4 text-[#B8C7D9]" />
            <input
              type="email"
              required
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              className="w-full rounded-lg border border-white/15 bg-[#071B36] py-2 pl-9 pr-3 text-sm text-white outline-none focus:border-[#16A58A]"
            />
          </div>
        </div>

        <div>
          <label className="mb-1.5 block text-xs font-medium text-[#B8C7D9]">
            Password
          </label>
          <div className="relative">
            <Lock className="pointer-events-none absolute left-3 top-2.5 h-4 w-4 text-[#B8C7D9]" />
            <input
              type="password"
              required
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              className="w-full rounded-lg border border-white/15 bg-[#071B36] py-2 pl-9 pr-3 text-sm text-white outline-none focus:border-[#16A58A]"
            />
          </div>
        </div>

        <button
          type="submit"
          disabled={loading}
          className="w-full rounded-lg bg-[#16A58A] py-2.5 text-sm font-semibold text-white transition hover:bg-[#138e77] disabled:opacity-60"
        >
          {loading ? "Signing in..." : "Sign In to Dashboard"}
        </button>
      </form>

      <div className="mt-6 rounded-xl border border-[#0878E8]/30 bg-[#0878E8]/10 p-3 text-xs text-[#B8C7D9]">
        <div className="mb-1 flex items-center gap-1.5 font-semibold text-white">
          <ShieldCheck className="h-4 w-4 text-[#FFD600]" />
          Local Demo Credentials (Dev Mode)
        </div>
        <p>Super Admin: superadmin@fitlife360.app / FitLifeAdmin!2026</p>
        <p>Trainer: trainer@fitlife360.app / TrainerPass!2026</p>
        <p>Analyst: analyst@fitlife360.app / AnalystPass!2026</p>
      </div>
    </div>
  );
}
