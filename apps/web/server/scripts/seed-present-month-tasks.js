import { pool } from "../lib/db";
import { getRandomStatus, getTaskCount, shuffle } from "./seed-tasks/dailyCounts";
import { formatDate, getTargetMonth, timestampFromDue } from "./seed-tasks/monthDates";
import { TASK_POOL, TASK_TIMES } from "./seed-tasks/taskPool";

// Only ever the shared demo account
const DEMO_EMAIL = "dayflow.demo@gmail.com";

/**
 * Rebuilds the demo account's tasks for one month (the current one, or SEED_YEAR / SEED_MONTH):
 * deletes that month's tasks, then inserts 2–8 a day, about 87% done. Demo account only.
 * Run from apps/web/server: bun run seed:present-month-tasks
 */

// Make up the tasks of one day, each with its own title and time
function createDayTasks(year, month, day) {
  const dueDate = formatDate(year, month, day);
  const times = shuffle(TASK_TIMES);
  return shuffle(TASK_POOL)
    .slice(0, getTaskCount(year, month, day))
    .map((task, index) => ({ ...task, status: getRandomStatus(), dueDate, dueTime: times[index], sortOrder: index + 1 }));
}

// Replace the month's tasks in one transaction: when something fails, the old tasks stay
async function replaceTasks(userId, monthStart, monthEnd, tasks) {
  const client = await pool.connect();
  try {
    await client.query("BEGIN");
    const { rowCount: deleted } = await client.query(
      "DELETE FROM df_tasks WHERE user_id = $1 AND due_date BETWEEN $2 AND $3",
      [userId, monthStart, monthEnd],
    );
    for (const task of tasks) {
      await client.query(
        `INSERT INTO df_tasks (user_id, title, description, status, priority, due_date, due_time, sort_order,
           created_at, updated_at, completed_at)
         VALUES ($1, $2, $3, $4, 'medium', $5, $6, $7, $8, $8, CASE WHEN $4 = 'done' THEN $8::timestamptz END)`,
        [userId, task.title, task.description, task.status, task.dueDate, task.dueTime, task.sortOrder,
          timestampFromDue(task.dueDate, task.dueTime)],
      );
    }
    await client.query("COMMIT");
    return deleted;
  } catch (error) {
    await client.query("ROLLBACK");
    throw error;
  } finally {
    client.release();
  }
}

async function main() {
  const { year, month, days } = getTargetMonth();
  const { rows: users } = await pool.query("SELECT id FROM auth.users WHERE email = $1", [DEMO_EMAIL]);
  if (!users.length) throw new Error(`${DEMO_EMAIL} does not exist in this database.`);
  const userId = users[0].id;

  const monthDays = Array.from({ length: days }, (_, index) => index + 1);
  const tasks = monthDays.flatMap((day) => createDayTasks(year, month, day));
  const deleted = await replaceTasks(userId, formatDate(year, month, 1), formatDate(year, month, days), tasks);

  const done = tasks.filter((task) => task.status === "done").length;
  console.log(`Demo account ${DEMO_EMAIL} (${userId})`);
  console.log(
    `${formatDate(year, month, 1)} to ${formatDate(year, month, days)}: deleted ${deleted}, ` +
      `inserted ${tasks.length} tasks, ${done} done (${Math.round((done / tasks.length) * 100)}%).`,
  );
}

try {
  await main();
} catch (error) {
  console.error(error instanceof Error ? error.message : String(error));
  process.exitCode = 1;
}
await pool.end();
