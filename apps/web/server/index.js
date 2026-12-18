import cors from "cors";
import express from "express";

import { requireUser } from "./auth";
import activities from "./routes/activities";
import activityCalls from "./routes/activityCalls";
import activityMeetings from "./routes/activityMeetings";
import activityTasks from "./routes/activityTasks";
import clientMessages from "./routes/clientMessages";
import clients from "./routes/clients";
import noteLinks from "./routes/noteLinks";
import notes from "./routes/notes";
import notifications from "./routes/notifications";
import portal from "./routes/portal";
import profile from "./routes/profile";
import projectLinks from "./routes/projectLinks";
import projects from "./routes/projects";
import reminders from "./routes/reminders";
import tasks from "./routes/tasks";
import todos from "./routes/todos";

const app = express();
const PORT = process.env.PORT || 4000;
// Vite uses 5173, or 5174 when that is taken
const CLIENT_ORIGIN = process.env.CLIENT_ORIGIN || "http://localhost:5173,http://localhost:5174";

// Browsers may call this API only from the client addresses. Bodies are JSON; long notes need the higher limit
app.use(cors({ origin: CLIENT_ORIGIN.split(",") }));
app.use(express.json({ limit: "5mb" }));

// Every route below needs a signed-in user
app.use(requireUser);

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
app.use("/activities", activities);
app.use("/activity-tasks", activityTasks);
app.use("/activity-meetings", activityMeetings);
app.use("/activity-calls", activityCalls);
app.use("/portal", portal);

// Postgres error codes caused by the request, not by a server fault
const DB_ERRORS = {
  23505: { status: 409, error: "A client with this email already exists." }, // the only unique rule
  23502: { status: 400, error: "A required value is missing." },
  23514: { status: 400, error: "A value is not allowed." },
  "22P02": { status: 400, error: "A value is not valid." },
  "22007": { status: 400, error: "A date is not valid." },
  "22008": { status: 400, error: "A date is not valid." },
};

// Turns any error into a clean response. Express sends errors of every route here
app.use((err, _req, res, _next) => {
  const dbError = DB_ERRORS[err.code ?? ""];
  if (dbError) return res.status(dbError.status).json({ error: dbError.error });

  // A body that is too large or is not JSON
  if (err.status && err.status < 500) return res.status(err.status).json({ error: "The request is not valid." });

  console.error(err);
  res.status(500).json({ error: "Something went wrong. Please try again." });
});

app.listen(PORT, (error) => {
  if (error) throw error; // such as a port that is already in use
  console.log(`Server running on http://localhost:${PORT}`);
});
