import crypto from "crypto";
import { NextResponse } from "next/server";
import { z } from "zod";
import { withPermission } from "@/lib/auth/api-helper";
import { mutateAdminStore, readAdminStore } from "@/lib/data/store";
import type { AdminDatabaseState, PermissionKey } from "@/lib/data/types";

type ArrayKeyOfState = {
  [K in keyof AdminDatabaseState]: AdminDatabaseState[K] extends Array<infer Item>
    ? Item extends { id: string }
      ? K
      : never
    : never;
}[keyof AdminDatabaseState];

export function createCollectionHandlers<K extends ArrayKeyOfState>(config: {
  key: K;
  responseKey: string;
  readPermission: PermissionKey;
  writePermission: PermissionKey;
  idPrefix: string;
  entityType: string;
  schema: z.ZodTypeAny;
  buildExtraFields?: (input: Record<string, unknown>) => Record<string, unknown>;
}) {
  type Item = AdminDatabaseState[K][number];

  async function GET() {
    return withPermission(config.readPermission, async () => {
      const db = readAdminStore();
      return NextResponse.json({ [config.responseKey]: db[config.key] });
    });
  }

  async function POST(request: Request) {
    return withPermission(config.writePermission, async (session) => {
      const parsed = config.schema.parse(await request.json()) as Record<string, unknown>;
      const id = `${config.idPrefix}-${crypto.randomUUID().slice(0, 8)}`;
      const extra = config.buildExtraFields ? config.buildExtraFields(parsed) : {};
      const record = { ...parsed, ...extra, id } as unknown as Item;

      mutateAdminStore(
        (state) => ({
          nextState: {
            ...state,
            [config.key]: [record, ...(state[config.key] as Item[])],
          },
          result: record,
        }),
        {
          adminEmail: session.email,
          action: `${config.entityType.toUpperCase()}_CREATED`,
          entityType: config.entityType,
          entityId: id,
          details: `Created ${config.entityType} (${id})`,
        }
      );

      return NextResponse.json({ item: record }, { status: 201 });
    });
  }

  async function PATCH(request: Request) {
    return withPermission(config.writePermission, async (session) => {
      const raw = (await request.json()) as Record<string, unknown>;
      const id = z.string().min(1).parse(raw.id);
      const { id: _ignored, ...rest } = raw;

      const updated = mutateAdminStore(
        (state) => {
          const list = [...(state[config.key] as Item[])];
          const idx = list.findIndex((item) => item.id === id);
          if (idx === -1) throw new Error(`${config.entityType} not found`);
          const extra = config.buildExtraFields ? config.buildExtraFields(rest) : {};
          const next = { ...list[idx], ...rest, ...extra, id } as Item;
          list[idx] = next;
          return { nextState: { ...state, [config.key]: list }, result: next };
        },
        {
          adminEmail: session.email,
          action: `${config.entityType.toUpperCase()}_UPDATED`,
          entityType: config.entityType,
          entityId: id,
          details: `Updated ${config.entityType} (${id})`,
        }
      );

      return NextResponse.json({ item: updated });
    });
  }

  async function DELETE(request: Request) {
    return withPermission(config.writePermission, async (session) => {
      const { searchParams } = new URL(request.url);
      const id = searchParams.get("id");
      if (!id) throw new Error("Missing id query parameter");

      mutateAdminStore(
        (state) => ({
          nextState: {
            ...state,
            [config.key]: (state[config.key] as Item[]).filter((i) => i.id !== id),
          },
          result: true,
        }),
        {
          adminEmail: session.email,
          action: `${config.entityType.toUpperCase()}_DELETED`,
          entityType: config.entityType,
          entityId: id,
          details: `Deleted ${config.entityType} (${id})`,
        }
      );

      return NextResponse.json({ deleted: true });
    });
  }

  return { GET, POST, PATCH, DELETE };
}
