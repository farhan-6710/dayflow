import cors from "cors";
import express from "express";

import { assistantLimit, loginLimit } from "./lib/rateLimits";
import { requireUser } from "./lib/requireUser";
import activities from "./routes/activities";
import activityMeetings from "./routes/activityMeetings";
import activityMessages from "./routes/activityMessages";
import activityTasks from "./routes/activityTasks";
import assistant from "./routes/assistant";
import auth from "./routes/auth";
import clientMessages from "./routes/clientMessages";
import clients from "./routes/clients";
import noteImages from "./routes/noteImages";
import noteLinks from "./routes/noteLinks";
import notes from "./routes/notes";
import notifications from "./routes/notifications";
import portal from "./routes/portal";
import profile from "./routes/profile";
import projectLinks from "./routes/projectLinks";
import projects from "./routes/projects";
import reminders from "./routes/reminders";
import screens from "./routes/screens";
import tasks from "./routes/tasks";
import todos from "./routes/todos";
import { io } from "./lib/socket";

const app = express();
const PORT = process.env.PORT || 4000;
// Vite uses 5173, or 5174 when that is taken
const CLIENT_ORIGINS = (process.env.CLIENT_ORIGIN || "http://localhost:5173,http://localhost:5174").split(",");

// The host's proxy passes on the visitor's address, which the limits below count by
app.set("trust proxy", 1);

// Tells Render and UptimeRobot that the server is awake. It comes first, so no limit or login check can block it
app.get("/health", (_req, res) => {
  res.json({ status: "ok" });
});

// Browsers may call this API only from the client addresses. Bodies are JSON; long notes need the higher limit
// The browser asks before its first request to an address, and remembers the answer for two hours
app.use(cors({ origin: CLIENT_ORIGINS, maxAge: 2 * 60 * 60 }));
app.use(express.json({ limit: "5mb" }));

// A request without a body gets an empty one, so every controller can read req.body
app.use((req, _res, next) => {
  req.body ??= {};
  next();
});

app.use("/auth", loginLimit, auth);

// Every route below needs a signed-in user
app.use(requireUser);

// Every app sends the user's time zone, such as "Asia/Kolkata", with each request. It says when their day starts
app.use((req, res, next) => {
  res.locals.timezone = req.get("Timezone") || "UTC";
  next();
});

// Each address goes to its route file, which picks the function in controllers/
app.use(screens);
app.use("/profile", profile);
app.use("/tasks", tasks);
app.use("/todos", todos);
app.use("/reminders", reminders);
app.use("/notifications", notifications);
app.use("/clients", clients);
app.use("/client-messages", clientMessages);
app.use("/projects", projects);
app.use("/project-links", projectLinks);
app.use("/notes", notes);
app.use("/note-links", noteLinks);
app.use("/note-images", noteImages);
app.use("/activities", activities);
app.use("/activities/tasks", activityTasks);
app.use("/activities/meetings", activityMeetings);
app.use("/activities/messages", activityMessages);
app.use("/portal", portal);
app.use("/assistant", assistantLimit, assistant);

// Postgres error codes caused by the request, not by a server fault
const DB_ERRORS = {
  23505: { status: 409, error: "A client with this email already exists." }, // the only unique rule
  23502: { status: 400, error: "A required value is missing." },
  23514: { status: 400, error: "A value is not allowed." },
  "22P02": { status: 400, error: "A value is not valid." },
  "22007": { status: 400, error: "A date is not valid." },
  "22023": { status: 400, error: "A time zone is not valid." },
  "22008": { status: 400, error: "A date is not valid." },
};

// Turns any error into a clean response. Express sends errors of every route here
app.use((err, _req, res, _next) => {
  const dbError = DB_ERRORS[err.code ?? ""];
  if (dbError) return res.status(dbError.status).json({ error: dbError.error });

  // Supabase refused, or the body is too large or not JSON
  if (err.status < 500) return res.status(err.status).json({ error: err.publicMessage ?? "The request is not valid." });

  console.error(err);
  res.status(500).json({ error: "Something went wrong. Please try again." });
});

const server = app.listen(PORT, (error) => {
  if (error) throw error; // such as a port that is already in use
  console.log(`Server running on http://localhost:${PORT}`);
});

// Live chat shares the port of the API
io.attach(server, { cors: { origin: CLIENT_ORIGINS } });
