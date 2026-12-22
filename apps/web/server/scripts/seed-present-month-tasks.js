import { pool } from "../lib/db";
import { countsForMonth, MAX_TASKS_PER_DAY, MIN_TASKS_PER_DAY, shuffle, statusesForCount } from "./seed-tasks/dailyCounts";
import { formatDate, resolveTargetMonth, timestampFromDue } from "./seed-tasks/monthDates";
import { TASK_POOL, TASK_TIMES } from "./seed-tasks/taskPool";

// Only ever the shared demo account
const DEMO_EMAIL = "dayflow.demo@gmail.com";

/**
 * Rebuilds the demo account's tasks for one month (the current one, or SEED_YEAR / SEED_MONTH):
 * deletes that month's tasks, then inserts 2–8 a day, about 85–90% done. Demo account only.
 * Run from apps/web/server: bun run seed:present-month-tasks
 */

async function main() {
  if (TASK_POOL.length < MAX_TASKS_PER_DAY || TASK_TIMES.length < MAX_TASKS_PER_DAY) {
    throw new Error("Task pool / times must cover MAX_TASKS_PER_DAY unique items.");
  }

  const { year, month, days } = resolveTargetMonth();
  const { rows: users } = await pool.query("SELECT id FROM auth.users WHERE email = $1", [DEMO_EMAIL]);
  if (!users.length) throw new Error(`${DEMO_EMAIL} does not exist in this database.`);
  const userId = users[0].id;

  const monthStart = formatDate(year, month, 1);
  const monthEnd = formatDate(year, month, days);
  const { rowCount: deleted } = await pool.query(
    "DELETE FROM df_tasks WHERE user_id = $1 AND due_date BETWEEN $2 AND $3",
    [userId, monthStart, monthEnd],
  );

  const dailyCounts = countsForMonth(year, month, days);
  let added = 0;
  const byStatus = { done: 0, in_progress: 0, overdue: 0 };

  for (let day = 1; day <= days; day += 1) {
    const dueDate = formatDate(year, month, day);
    const count = dailyCounts[day - 1] ?? MIN_TASKS_PER_DAY;
    const picked = shuffle(TASK_POOL).slice(0, count);
    const times = shuffle(TASK_TIMES);
    const statuses = statusesForCount(picked.length);

    for (const [slot, task] of picked.entries()) {
      const dueTime = times[slot];
      const stamp = timestampFromDue(dueDate, dueTime);
      const status = statuses[slot];
      byStatus[status] += 1;
      await pool.query(
        `INSERT INTO df_tasks (user_id, title, description, status, priority, due_date, due_time, sort_order, created_at, updated_at)
         VALUES ($1, $2, $3, $4, 'medium', $5, $6, $7, $8, $8)`,
        [userId, task.title, task.description, status, dueDate, dueTime, slot + 1, stamp],
      );
    }
    added += picked.length;
    console.log(`  ${dueDate}: ${picked.length} tasks`);
  }

  const monthLabel = new Date(year, month - 1, 1).toLocaleString("en-US", { month: "long", year: "numeric" });
  const donePct = added ? Math.round((byStatus.done / added) * 100) : 0;
  console.log(`Demo account ${DEMO_EMAIL} (${userId})`);
  console.log(
    `${monthLabel}: deleted ${deleted}, inserted ${added} tasks (${days} days) — ` +
      `${byStatus.done} done (${donePct}%), ${byStatus.in_progress} in progress, ${byStatus.overdue} overdue.`,
  );
}

try {
  await main();
} catch (error) {
  console.error(error instanceof Error ? error.message : String(error));
  process.exitCode = 1;
}
await pool.end();
