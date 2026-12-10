"use client";

import React, { useEffect, useState } from "react";
import { Badge, inputCls, Panel, secondaryBtnCls } from "@/components/ui/Primitives";
import type { AppUserRecord } from "@/lib/data/types";

export function UsersModule({ canWrite }: { canWrite: boolean }) {
  const [users, setUsers] = useState<AppUserRecord[]>([]);
  const [q, setQ] = useState("");
  const [statusFilter, setStatusFilter] = useState("all");
  const [tierFilter, setTierFilter] = useState("all");
  const [selected, setSelected] = useState<AppUserRecord | null>(null);
  const [feedback, setFeedback] = useState<string | null>(null);

  async function loadUsers() {
    const params = new URLSearchParams({ q, status: statusFilter, tier: tierFilter });
    const res = await fetch(`/api/users?${params.toString()}`);
    const data = await res.json();
    if (res.ok) setUsers(data.users);
  }

  useEffect(() => {
    loadUsers();
  }, [q, statusFilter, tierFilter]);

  async function updateUser(
    id: string,
    patch: Partial<Pick<AppUserRecord, "accountStatus" | "subscriptionTier">>
  ) {
    setFeedback(null);
    const res = await fetch("/api/users", {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ id, ...patch }),
    });
    const data = await res.json();
    if (!res.ok) {
      setFeedback(data.error || "Update failed");
      return;
    }
    setFeedback(`Updated ${data.user.fullName}`);
    await loadUsers();
    if (selected?.id === id) setSelected(data.user);
  }

  return (
    <div className="space-y-4">
      <Panel
        title="User Management"
        subtitle="Search users, review fitness goals & streaks, and manage account/subscription status"
      >
        <div className="mb-4 grid grid-cols-1 gap-3 md:grid-cols-3">
          <input
            className={inputCls}
            placeholder="Search by name or email..."
            value={q}
            onChange={(e) => setQ(e.target.value)}
          />
          <select
            className={inputCls}
            value={statusFilter}
            onChange={(e) => setStatusFilter(e.target.value)}
          >
            <option value="all">All Account Statuses</option>
            <option value="active">Active</option>
            <option value="restricted">Restricted</option>
            <option value="deactivated">Deactivated</option>
          </select>
          <select
            className={inputCls}
            value={tierFilter}
            onChange={(e) => setTierFilter(e.target.value)}
          >
            <option value="all">All Subscription Tiers</option>
            <option value="free">Free Plan</option>
            <option value="premium">Premium Plan</option>
          </select>
        </div>

        {feedback && (
          <p className="mb-3 rounded-lg bg-[#16A58A]/20 px-3 py-2 text-xs text-[#16A58A]">
            {feedback}
          </p>
        )}

        <div className="overflow-x-auto">
          <table className="w-full text-left text-xs">
            <thead>
              <tr className="border-b border-white/10 text-[#B8C7D9]">
                <th className="py-2.5 pr-3">User</th>
                <th className="py-2.5 pr-3">Level / Location</th>
                <th className="py-2.5 pr-3">Workouts / Streak</th>
                <th className="py-2.5 pr-3">Plan</th>
                <th className="py-2.5 pr-3">Status</th>
                <th className="py-2.5 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-white/5">
              {users.map((u) => (
                <tr key={u.id} className="hover:bg-white/5">
                  <td className="py-3 pr-3">
                    <p className="font-semibold text-white">{u.fullName}</p>
                    <p className="text-[11px] text-[#B8C7D9]">{u.email}</p>
                  </td>
                  <td className="py-3 pr-3 text-[#B8C7D9]">
                    {u.fitnessLevel} • {u.preferredLocation}
                    <div className="text-[11px] text-white/70">{u.primaryGoal}</div>
                  </td>
                  <td className="py-3 pr-3">
                    <span className="font-semibold text-white">{u.workoutsCompleted}</span>{" "}
                    <span className="text-[#FFD600]">({u.currentStreak}d streak)</span>
                  </td>
                  <td className="py-3 pr-3">
                    <Badge tone={u.subscriptionTier === "premium" ? "gold" : "muted"}>
                      {u.subscriptionTier.toUpperCase()}
                    </Badge>
                  </td>
                  <td className="py-3 pr-3">
                    <Badge
                      tone={
                        u.accountStatus === "active"
                          ? "teal"
                          : u.accountStatus === "restricted"
                          ? "gold"
                          : "red"
                      }
                    >
                      {u.accountStatus}
                    </Badge>
                  </td>
                  <td className="py-3 text-right">
                    <div className="inline-flex flex-wrap justify-end gap-1.5">
                      <button
                        className={secondaryBtnCls}
                        onClick={() => setSelected(u)}
                      >
                        Details
                      </button>
                      {canWrite && (
                        <>
                          <button
                            className={secondaryBtnCls}
                            onClick={() =>
                              updateUser(u.id, {
                                subscriptionTier:
                                  u.subscriptionTier === "premium" ? "free" : "premium",
                              })
                            }
                          >
                            {u.subscriptionTier === "premium" ? "Set Free" : "Grant Pro"}
                          </button>
                          <button
                            className={secondaryBtnCls}
                            onClick={() =>
                              updateUser(u.id, {
                                accountStatus:
                                  u.accountStatus === "active" ? "restricted" : "active",
                              })
                            }
                          >
                            {u.accountStatus === "active" ? "Restrict" : "Activate"}
                          </button>
                        </>
                      )}
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </Panel>

      {selected && (
        <Panel
          title={`User Profile: ${selected.fullName}`}
          subtitle={selected.isDemoData ? "Demonstration account record" : "Registered account"}
          actions={
            <button className={secondaryBtnCls} onClick={() => setSelected(null)}>
              Close
            </button>
          }
        >
          <div className="grid grid-cols-1 gap-3 text-xs sm:grid-cols-3">
            <div className="rounded-xl bg-[#071B36] p-3">
              <p className="text-[#B8C7D9]">Primary Goal</p>
              <p className="mt-1 font-semibold text-white">{selected.primaryGoal}</p>
            </div>
            <div className="rounded-xl bg-[#071B36] p-3">
              <p className="text-[#B8C7D9]">Joined Date</p>
              <p className="mt-1 font-semibold text-white">
                {new Date(selected.joinedAt).toLocaleDateString()}
              </p>
            </div>
            <div className="rounded-xl bg-[#071B36] p-3">
              <p className="text-[#B8C7D9]">Account Status</p>
              <p className="mt-1 font-semibold text-white">{selected.accountStatus}</p>
            </div>
          </div>
        </Panel>
      )}
    </div>
  );
}
