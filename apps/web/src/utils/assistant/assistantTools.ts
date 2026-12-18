/**
 * Runs the assistant's tool calls in the browser with the signed-in user's own Supabase session, so
 * RLS decides what it can see. Declarations live in supabase/functions/assistant/assistantTools.ts.
 */
import { findClients, findProjects, searchNotes } from "@/utils/assistant/assistantRecordTools";
import { getSchedule, getTasks, getTodos } from "@/utils/assistant/assistantScheduleTools";
import type { AssistantTool } from "@/utils/assistant/assistantToolHelpers";
import type { AssistantToolArgs, AssistantToolResult } from "@/types/assistant/assistant";

const TOOLS: Record<string, AssistantTool> = {
  find_projects: findProjects,
  find_clients: findClients,
  get_tasks: getTasks,
  get_schedule: getSchedule,
  get_todos: getTodos,
  search_notes: searchNotes,
};

/** Never throws: a failure becomes an error the model can explain to the user. */
export async function runAssistantTool(userId: string, name: string, args: AssistantToolArgs = {}): Promise<AssistantToolResult> {
  const tool = TOOLS[name];
  if (!tool) return { error: `Unknown tool ${name}.` };
  try {
    return await tool(userId, args);
  } catch (error) {
    return { error: error instanceof Error ? error.message : "Could not load that data." };
  }
}
