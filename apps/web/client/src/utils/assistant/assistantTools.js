/**
 * Runs the assistant's tool calls in the browser through the API, so
 * the server decides what the signed-in user can see. The tools are described to the model in server/assistant/tools.js.
 */
import { findClients, findProjects, searchNotes } from "@/utils/assistant/assistantRecordTools";
import { getSchedule, getTasks, getTodos } from "@/utils/assistant/assistantScheduleTools";

const TOOLS = {
  find_projects: findProjects,
  find_clients: findClients,
  get_tasks: getTasks,
  get_schedule: getSchedule,
  get_todos: getTodos,
  search_notes: searchNotes,
  // Reminders are only in the mobile app
  get_reminders: async () => ({ error: "Reminders are only in the DayFlow mobile app. Open it to see them." }),
};

/** Never throws: a failure becomes an error the model can explain to the user. */
export async function runAssistantTool(name, args = {}) {
  const tool = TOOLS[name];
  if (!tool) return { error: `Unknown tool ${name}.` };
  try {
    return await tool(args);
  } catch (error) {
    return { error: error instanceof Error ? error.message : "Could not load that data." };
  }
}
