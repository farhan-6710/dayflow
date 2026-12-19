import { useEffect, useState } from "react";
import { useQuery, useQueryClient } from "@tanstack/react-query";

import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { socket } from "@/lib/socket";
import { fetchActivityMessages } from "@/services/client-activities/activityMessagesService";
import { hideMessage, showMessage } from "@/utils/client-activities/chatCache";

// The chat of one project. New, changed and deleted messages show the moment they are saved
// isPaused: the live connection is lost and being tried again
export function useActivityMessages(projectId) {
  const queryClient = useQueryClient();
  const [isPaused, setIsPaused] = useState(false);

  // Fetch the chat messages using the activity messages API
  const messages = useQuery({
    queryKey: QUERY_KEYS.ACTIVITY_MESSAGES(projectId),
    queryFn: () => fetchActivityMessages(projectId),
  });

  // Listen while this chat is open. Every (re)connection loads it again, for what happened in between
  useEffect(() => {
    const listeners = {
      "activity-message": (message) => showMessage(queryClient, message),
      "activity-message-deleted": (message) => hideMessage(queryClient, message),
      connect: () => {
        setIsPaused(false);
        queryClient.invalidateQueries({ queryKey: QUERY_KEYS.ACTIVITY_MESSAGES(projectId) });
      },
      disconnect: () => setIsPaused(true),
      connect_error: () => setIsPaused(true),
    };
    Object.entries(listeners).forEach(([event, listener]) => socket.on(event, listener));
    socket.connect();

    return () => {
      Object.entries(listeners).forEach(([event, listener]) => socket.off(event, listener));
      socket.disconnect();
    };
  }, [projectId, queryClient]);

  return { messages, isPaused };
}
