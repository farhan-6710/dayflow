// Adds messages that are not in the list yet. The same message can arrive twice: live, and with a reload
export function mergeMessages(messages, others) {
  const ids = new Set(messages.map((message) => message.id));
  return [...messages, ...others.filter((message) => !ids.has(message.id))];
}
