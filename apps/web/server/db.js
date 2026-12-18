import pg from "pg";

if (!process.env.DATABASE_URL) {
  throw new Error("DATABASE_URL is missing. Add it to apps/web/server/.env.");
}

// Keep dates as text, such as "2026-12-18". A Date object could shift the day
pg.types.setTypeParser(pg.types.builtins.DATE, (value) => value);

export const pool = new pg.Pool({
  connectionString: process.env.DATABASE_URL,
  connectionTimeoutMillis: 10_000, // answer with an error instead of waiting forever
});

// The database may close a connection nobody is using. The pool opens a new one, so this only logs.
// Without it, the whole server would stop
pool.on("error", (error) => console.error("Idle database connection closed:", error.message));
