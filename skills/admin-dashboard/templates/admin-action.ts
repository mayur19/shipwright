// Pattern for every admin write. Copy to src/server/actions/<module>.ts and adapt.
// Order matters: authorise -> validate -> read before -> write -> audit -> revalidate.
"use server";

import { revalidatePath } from "next/cache";
import { z } from "zod";

import { requireAdmin } from "@/server/auth"; // throws/redirects if not an admin
import { writeAudit } from "@/server/audit"; // append-only, server-only
import { readFlag, writeFlag } from "@/server/backend"; // backend-specific, server-only

// Shared with the form (lib/schemas/) so client hints and server checks never drift.
const UpdateFlagInput = z.object({
  key: z.string().regex(/^[a-z0-9_]{1,64}$/, "Use lowercase letters, digits and _"),
  enabled: z.boolean(),
  reason: z.string().trim().min(3, "Say why you are changing this").max(500),
});

export type ActionResult = { ok: true } | { ok: false; error: string };

export async function updateFlag(raw: unknown): Promise<ActionResult> {
  const admin = await requireAdmin(); // verifies the session server-side; never trust the client

  const parsed = UpdateFlagInput.safeParse(raw);
  if (!parsed.success) {
    return { ok: false, error: parsed.error.issues[0]?.message ?? "Invalid input" };
  }
  const input = parsed.data;

  try {
    const before = await readFlag(input.key);
    if (before === null) return { ok: false, error: "Unknown flag" };

    const after = { ...before, enabled: input.enabled };
    await writeFlag(input.key, after);

    await writeAudit({
      actorId: admin.uid,
      actorEmail: admin.email,
      action: "flag.update",
      target: `flags/${input.key}`,
      before,
      after,
      reason: input.reason,
    });
  } catch (err) {
    // Log details server-side; return a short, safe message to the browser.
    console.error("updateFlag failed", { key: input.key, actor: admin.uid, err });
    return { ok: false, error: "Could not save the change. Nothing was published." };
  }

  revalidatePath("/flags");
  return { ok: true };
}
