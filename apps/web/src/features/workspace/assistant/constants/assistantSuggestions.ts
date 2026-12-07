import { CalendarDays, CircleCheck, FolderKanban, ListTodo, type LucideIcon } from "lucide-react";

import { BRAND_ASSISTANT_NAME } from "@/shared/brand/brandManifest";

export type AssistantSuggestion = {
  label: string;
  icon: LucideIcon;
};

/** Starter questions on the empty assistant panel; each one maps to a tool the assistant has. */
export const ASSISTANT_SUGGESTIONS: AssistantSuggestion[] = [
  { label: "Show my pending tasks", icon: CircleCheck },
  { label: "How do I create a new task?", icon: ListTodo },
  { label: "View today's schedule", icon: CalendarDays },
  { label: "Summarize my projects", icon: FolderKanban },
];

/** From brandManifest.json; the Edge Function repeats it in supabase/functions/assistant/assistantInstructions.ts. */
export const ASSISTANT_NAME = BRAND_ASSISTANT_NAME;
export const ASSISTANT_SHORTCUT_KEY = "j";
