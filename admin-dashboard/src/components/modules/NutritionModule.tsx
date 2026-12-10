"use client";

import React, { useEffect, useState } from "react";
import { Plus, Trash2 } from "lucide-react";
import { Badge, inputCls, Panel, primaryBtnCls } from "@/components/ui/Primitives";
import type { FoodRecord } from "@/lib/data/types";

export function NutritionModule({ canWrite }: { canWrite: boolean }) {
  const [foods, setFoods] = useState<FoodRecord[]>([]);
  const [search, setSearch] = useState("");
  const [showAdd, setShowAdd] = useState(false);

  const [form, setForm] = useState({
    name: "",
    nameHi: "",
    category: "Roti, Rice & Grains",
    servingLabel: "1 katori",
    servingGrams: 150,
    caloriesKcal: 150,
    proteinG: 5,
    carbsG: 25,
    fatG: 2,
    fiberG: 3,
    sourceReference: "IFCT Reference",
  });

  async function load() {
    const res = await fetch("/api/foods");
    const data = await res.json();
    if (res.ok) setFoods(data.foods);
  }

  useEffect(() => {
    load();
  }, []);

  async function addFood(e: React.FormEvent) {
    e.preventDefault();
    const res = await fetch("/api/foods", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        ...form,
        isIndianStaple: true,
        dietTags: ["vegetarian"],
        isVerified: true,
      }),
    });
    if (res.ok) {
      setShowAdd(false);
      setForm({ ...form, name: "", nameHi: "" });
      await load();
    }
  }

  async function deleteFood(id: string) {
    await fetch(`/api/foods?id=${encodeURIComponent(id)}`, { method: "DELETE" });
    await load();
  }

  const visible = foods.filter(
    (f) =>
      !search ||
      f.name.toLowerCase().includes(search.toLowerCase()) ||
      f.category.toLowerCase().includes(search.toLowerCase())
  );

  return (
    <Panel
      title="Indian Food & Nutrition Database"
      subtitle="Manage verified Indian staple meals, macro values, fiber, and serving sizes"
      actions={
        canWrite && (
          <button className={primaryBtnCls} onClick={() => setShowAdd((v) => !v)}>
            <Plus className="h-4 w-4" />
            {showAdd ? "Close" : "Add Food Entry"}
          </button>
        )
      }
    >
      {showAdd && canWrite && (
        <form
          onSubmit={addFood}
          className="mb-5 grid grid-cols-1 gap-3 rounded-xl border border-[#16A58A]/30 bg-[#071B36] p-4 md:grid-cols-4"
        >
          <input
            className={inputCls}
            placeholder="Food Name (e.g. Dal Khichdi)"
            required
            value={form.name}
            onChange={(e) => setForm({ ...form, name: e.target.value })}
          />
          <input
            className={inputCls}
            placeholder="Hindi Name"
            value={form.nameHi}
            onChange={(e) => setForm({ ...form, nameHi: e.target.value })}
          />
          <input
            className={inputCls}
            placeholder="Serving Label"
            required
            value={form.servingLabel}
            onChange={(e) => setForm({ ...form, servingLabel: e.target.value })}
          />
          <input
            className={inputCls}
            type="number"
            placeholder="Grams"
            value={form.servingGrams}
            onChange={(e) => setForm({ ...form, servingGrams: Number(e.target.value) })}
          />
          <input
            className={inputCls}
            type="number"
            placeholder="Calories (kcal)"
            value={form.caloriesKcal}
            onChange={(e) => setForm({ ...form, caloriesKcal: Number(e.target.value) })}
          />
          <input
            className={inputCls}
            type="number"
            step="0.1"
            placeholder="Protein (g)"
            value={form.proteinG}
            onChange={(e) => setForm({ ...form, proteinG: Number(e.target.value) })}
          />
          <input
            className={inputCls}
            type="number"
            step="0.1"
            placeholder="Carbs (g)"
            value={form.carbsG}
            onChange={(e) => setForm({ ...form, carbsG: Number(e.target.value) })}
          />
          <input
            className={inputCls}
            type="number"
            step="0.1"
            placeholder="Fat (g)"
            value={form.fatG}
            onChange={(e) => setForm({ ...form, fatG: Number(e.target.value) })}
          />
          <div className="flex justify-end md:col-span-4">
            <button type="submit" className={primaryBtnCls}>
              Save Food
            </button>
          </div>
        </form>
      )}

      <input
        className={`${inputCls} mb-4`}
        placeholder="Search Indian foods (e.g. Roti, Dal, Paneer, Poha, Idli)..."
        value={search}
        onChange={(e) => setSearch(e.target.value)}
      />

      <div className="overflow-x-auto">
        <table className="w-full text-left text-xs">
          <thead>
            <tr className="border-b border-white/10 text-[#B8C7D9]">
              <th className="py-2 pr-3">Food</th>
              <th className="py-2 pr-3">Serving</th>
              <th className="py-2 pr-3">Calories</th>
              <th className="py-2 pr-3">P / C / F / Fiber (g)</th>
              <th className="py-2 pr-3">Source</th>
              {canWrite && <th className="py-2 text-right">Action</th>}
            </tr>
          </thead>
          <tbody className="divide-y divide-white/5">
            {visible.map((f) => (
              <tr key={f.id}>
                <td className="py-2.5 pr-3">
                  <p className="font-semibold text-white">
                    {f.name} {f.nameHi && <span className="text-[#B8C7D9]">({f.nameHi})</span>}
                  </p>
                  <p className="text-[11px] text-[#B8C7D9]">{f.category}</p>
                </td>
                <td className="py-2.5 pr-3 text-[#B8C7D9]">
                  {f.servingLabel} ({f.servingGrams}g)
                </td>
                <td className="py-2.5 pr-3 font-semibold text-[#FFD600]">
                  {f.caloriesKcal} kcal
                </td>
                <td className="py-2.5 pr-3 text-white">
                  {f.proteinG}g / {f.carbsG}g / {f.fatG}g / {f.fiberG}g
                </td>
                <td className="py-2.5 pr-3">
                  <Badge tone="teal">{f.sourceReference}</Badge>
                </td>
                {canWrite && (
                  <td className="py-2.5 text-right">
                    <button
                      className="rounded-lg border border-red-400/30 p-1.5 text-red-300 hover:bg-red-500/15"
                      onClick={() => deleteFood(f.id)}
                    >
                      <Trash2 className="h-3.5 w-3.5" />
                    </button>
                  </td>
                )}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </Panel>
  );
}
