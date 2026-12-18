import { createClient } from "@supabase/supabase-js";

import { DEMO_ACCOUNT } from "../src/constants/auth/demoAccount";
import { DB } from "../src/services/supabase/db";
import { countsForMonth, MAX_TASKS_PER_DAY, MIN_TASKS_PER_DAY, shuffle, statusesForCount, type SeedStatus } from "./seed-tasks/dailyCounts";
import { formatDate, resolveTargetMonth, timestampFromDue } from "./seed-tasks/monthDates";
import { TASK_POOL, TASK_TIMES } from "./seed-tasks/taskPool";

/**
 * Rebuilds the demo account's tasks for one month (the current one, or SEED_YEAR / SEED_MONTH):
 * deletes that month's tasks, then inserts 2–8 a day, about 85–90% done. Demo account only.
 * Run from apps/web: bun run seed:present-month-tasks
 */

function requireEnv(...names: string[]): string {
  for (const name of names) {
    const value = process.env[name]?.trim();
    if (value) return value;
  }
  throw new Error(`Missing ${names.join(" or ")}. Add it to apps/web/.env before running.`);
}

async function main() {
  if (TASK_POOL.length < MAX_TASKS_PER_DAY || TASK_TIMES.length < MAX_TASKS_PER_DAY) {
    throw new Error("Task pool / times must cover MAX_TASKS_PER_DAY unique items.");
  }

  const { year, month, days } = resolveTargetMonth();
  const supabase = createClient(
    requireEnv("VITE_SUPABASE_URL"),
    requireEnv("VITE_SUPABASE_PUBLISHABLE_KEY"),
  );

  const email = requireEnv("SEED_EMAIL", "EMAIL").toLowerCase();
  const password = requireEnv("SEED_PASSWORD", "PASSWORD");
  if (email !== DEMO_ACCOUNT.email.toLowerCase()) {
    throw new Error(`Refusing to seed ${email}. This script is only for ${DEMO_ACCOUNT.email}.`);
  }

  const { data: auth, error: authError } = await supabase.auth.signInWithPassword({
    email: DEMO_ACCOUNT.email,
    password,
  });
  if (authError) throw new Error(`Sign-in failed: ${authError.message}`);
  const userId = auth.user?.id;
  if (!userId) throw new Error("Sign-in succeeded but no user id was returned.");

  const monthStart = formatDate(year, month, 1);
  const monthEnd = formatDate(year, month, days);
  const { error: deleteError, count: deleted } = await supabase
    .from(DB.TASKS.TABLE)
    .delete({ count: "exact" })
    .eq("user_id", userId)
    .gte("due_date", monthStart)
    .lte("due_date", monthEnd);
  if (deleteError) throw new Error(`Failed to delete ${monthStart}–${monthEnd} tasks: ${deleteError.message}`);

  const dailyCounts = countsForMonth(year, month, days);
  let added = 0;
  const byStatus: Record<SeedStatus, number> = { done: 0, in_progress: 0, missed: 0 };

  for (let day = 1; day <= days; day += 1) {
    const dueDate = formatDate(year, month, day);
    const count = dailyCounts[day - 1] ?? MIN_TASKS_PER_DAY;
    const picked = shuffle(TASK_POOL).slice(0, count);
    const times = shuffle(TASK_TIMES);
    const statuses = statusesForCount(picked.length);
    const rows = picked.map((task, slot) => {
      const dueTime = times[slot]!;
      const stamp = timestampFromDue(dueDate, dueTime);
      const status = statuses[slot]!;
      byStatus[status] += 1;
      return {
        user_id: userId,
        title: task.title,
        description: task.description,
        status,
        priority: "medium" as const,
        due_date: dueDate,
        due_time: dueTime,
        sort_order: slot + 1,
        created_at: stamp,
        updated_at: stamp,
      };
    });

    const { error } = await supabase.from(DB.TASKS.TABLE).insert(rows);
    if (error) throw new Error(`Failed to insert tasks for ${dueDate}: ${error.message}`);
    added += rows.length;
    console.log(`  ${dueDate}: ${rows.length} tasks`);
  }

  const monthLabel = new Date(year, month - 1, 1).toLocaleString("en-US", { month: "long", year: "numeric" });
  const donePct = added ? Math.round((byStatus.done / added) * 100) : 0;
  console.log(`Signed in as ${DEMO_ACCOUNT.email} (${userId})`);
  console.log(
    `${monthLabel}: deleted ${deleted ?? 0}, inserted ${added} tasks (${days} days) — ` +
      `${byStatus.done} done (${donePct}%), ${byStatus.in_progress} in progress, ${byStatus.missed} missed.`,
  );
}

try {
  await main();
} catch (error) {
  console.error(error instanceof Error ? error.message : String(error));
  process.exit(1);
}
