import { QUERY_KEYS } from "@/constants/shared/queryKeys";

// Changes a loaded chat at once. A load that is still running started too early to know, so it starts again
function changeChat(queryClient, projectId, change) {
  const queryKey = QUERY_KEYS.ACTIVITY_MESSAGES(projectId);
  queryClient.setQueryData(queryKey, (messages) => messages && change(messages));
  if (queryClient.isFetching({ queryKey })) queryClient.invalidateQueries({ queryKey });
}

// Adds a message, or replaces the older version of it. The same message can arrive twice
export function showMessage(queryClient, message) {
  changeChat(queryClient, message.project_id, (messages) =>
    messages.some((item) => item.id === message.id)
      ? messages.map((item) => (item.id === message.id ? message : item))
      : [...messages, message],
  );
}

// Take a deleted message out of the loaded chat
export function hideMessage(queryClient, { id, project_id }) {
  changeChat(queryClient, project_id, (messages) => messages.filter((item) => item.id !== id));
}
