import { CalendarDays, CircleCheck, FolderKanban, ListTodo, type LucideIcon } from "lucide-react";

import { BRAND_ASSISTANT_NAME } from "@/constants/brand/brandManifest";

type AssistantSuggestion = {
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

/** From brand_manifest.ts; the Edge Function repeats it in supabase/functions/assistant/assistantInstructions.ts. */
export const ASSISTANT_NAME = BRAND_ASSISTANT_NAME;
export const ASSISTANT_SHORTCUT_KEY = "j";

/** One chat bubble, yours or the assistant's. */
export const ASSISTANT_BUBBLE_CLASS = "max-w-[85%] rounded-2xl px-3.5 py-2.5 text-sm leading-relaxed shadow-xs";
