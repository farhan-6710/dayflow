/** One key per signed-in user, so another account in the same tab never sees this chat. */
const KEY_PREFIX = "dayflow.assistant-chat:";

const EMPTY_CHAT = { messages: [], history: [] };

function isRecord(value) {
  return typeof value === "object" && value !== null;
}

function isMessage(value) {
  return (
    isRecord(value) &&
    typeof value.id === "string" &&
    (value.role === "user" || value.role === "assistant") &&
    typeof value.text === "string"
  );
}

function isContent(value) {
  return isRecord(value) && (value.role === "user" || value.role === "model") && Array.isArray(value.parts);
}

/** The chat saved in this tab, or an empty one when there is none or it is unreadable. */
export function loadChat(userId) {
  try {
    const raw = sessionStorage.getItem(KEY_PREFIX + userId);
    if (!raw) return EMPTY_CHAT;
    const parsed = JSON.parse(raw);
    if (!isRecord(parsed) || !Array.isArray(parsed.messages) || !Array.isArray(parsed.history)) return EMPTY_CHAT;
    if (!parsed.messages.every(isMessage) || !parsed.history.every(isContent)) return EMPTY_CHAT;
    return { messages: parsed.messages, history: parsed.history };
  } catch {
    // Storage blocked (private mode) or corrupt JSON: start a fresh chat.
    return EMPTY_CHAT;
  }
}

/** Saves the chat for this tab's session; an empty chat removes the entry. */
export function saveChat(userId, chat) {
  try {
    if (chat.messages.length === 0) {
      sessionStorage.removeItem(KEY_PREFIX + userId);
    } else {
      sessionStorage.setItem(KEY_PREFIX + userId, JSON.stringify(chat));
    }
  } catch {
    // Storage blocked or full: the chat still works, it just won't survive a refresh.
  }
}

/** Older turns are dropped so a long chat stays inside the function's limit. */
const MAX_HISTORY = 30;

/** Keeps the history starting at a plain user question, never mid tool exchange. */
export function trimHistory(history) {
  if (history.length <= MAX_HISTORY) return history;
  const start = history.findIndex(
    (content, index) => index >= history.length - MAX_HISTORY && content.role === "user" && content.parts.some((part) => part.text),
  );
  return start > 0 ? history.slice(start) : history;
}
