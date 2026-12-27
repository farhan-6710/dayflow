import { keepPreviousData, useQuery } from "@tanstack/react-query";

import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { fetchActivitiesByDates } from "@/services/client-activities/activitiesService";
import { fetchTasksByDates } from "@/services/tasks/tasksService";
import { buildMonthDays } from "@/utils/my-calendar/calendarGrid";
import { groupByDate, toCalendarItems } from "@/utils/my-calendar/calendarItems";
import { serializeDateValue } from "@/utils/shared/dateValue";

// Selecting a day or going back to a month does not load it again within a minute. A save still does
const FRESH_FOR_MS = 60 * 1000;

// The tasks, client tasks and meetings of the six weeks the month view shows around a date.
// clientId: only the items of this client, or "" for all.
// While another month loads, the items of the one before stay
export function useCalendarItems(date, clientId) {
  const days = buildMonthDays(date);
  const from = serializeDateValue(days[0]);
  const to = serializeDateValue(days.at(-1));

  // Fetch the tasks using the tasks API
  const tasks = useQuery({
    queryKey: QUERY_KEYS.TASKS_OF_CALENDAR_DAYS(from, to),
    queryFn: () => fetchTasksByDates(from, to),
    placeholderData: keepPreviousData,
    staleTime: FRESH_FOR_MS,
  });

  // Fetch the client tasks and meetings using the activities API
  const activities = useQuery({
    queryKey: QUERY_KEYS.ACTIVITIES_OF_CALENDAR_DAYS(from, to),
    queryFn: () => fetchActivitiesByDates(from, to),
    placeholderData: keepPreviousData,
    staleTime: FRESH_FOR_MS,
  });

  const items = toCalendarItems(tasks.data ?? [], activities.data ?? { tasks: [], meetings: [] });

  return {
    itemsByDate: groupByDate(items.filter((item) => !clientId || item.clientId === clientId)),
    isPending: tasks.isPending || activities.isPending,
    isLoadingMonth: tasks.isPlaceholderData || activities.isPlaceholderData,
    isError: tasks.isError || activities.isError,
    isLoadingError: tasks.isLoadingError || activities.isLoadingError,
    refetch: () => {
      tasks.refetch();
      activities.refetch();
    },
  };
}
