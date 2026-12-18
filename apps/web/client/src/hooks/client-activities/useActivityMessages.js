import { useEffect, useState } from "react";
import { useQuery, useQueryClient } from "@tanstack/react-query";

import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { socket } from "@/lib/socket";
import { fetchActivityMessages } from "@/services/client-activities/activityMessagesService";
import { mergeMessages } from "@/utils/client-activities/mergeMessages";

// The chat of one project, with new messages added the moment they are sent.
// isPaused: the live connection is lost and being tried again
export function useActivityMessages(projectId) {
  const queryClient = useQueryClient();
  const [isPaused, setIsPaused] = useState(false);

  // Load the messages, and keep any that arrived live while they were loading
  const messages = useQuery({
    queryKey: QUERY_KEYS.ACTIVITY_MESSAGES(projectId),
    queryFn: async () => {
      const saved = await fetchActivityMessages(projectId);
      return mergeMessages(saved, queryClient.getQueryData(QUERY_KEYS.ACTIVITY_MESSAGES(projectId)) ?? []);
    },
  });

  // Listen while this chat is open
  useEffect(() => {
    const onMessage = (message) => {
      queryClient.setQueryData(QUERY_KEYS.ACTIVITY_MESSAGES(message.project_id), (current) =>
        mergeMessages(current ?? [], [message]),
      );
    };
    // Load again after every (re)connection, for messages sent in between
    const onConnect = () => {
      setIsPaused(false);
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.ACTIVITY_MESSAGES(projectId) });
    };
    const onLost = () => setIsPaused(true);

    socket.on("activity-message", onMessage);
    socket.on("connect", onConnect);
    socket.on("disconnect", onLost);
    socket.on("connect_error", onLost);
    socket.connect();

    return () => {
      socket.off("activity-message", onMessage);
      socket.off("connect", onConnect);
      socket.off("disconnect", onLost);
      socket.off("connect_error", onLost);
      socket.disconnect();
    };
  }, [projectId, queryClient]);

  return { messages, isPaused };
}
