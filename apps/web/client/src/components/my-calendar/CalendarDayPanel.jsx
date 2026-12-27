import { format } from "date-fns";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Plus } from "lucide-react";

import CalendarActivityRow from "@/components/my-calendar/CalendarActivityRow";
import EmptyState from "@/components/shared/EmptyState";
import LoadingSkeleton from "@/components/shared/LoadingSkeleton";
import FadeIn from "@/components/shared/FadeIn";
import SortableList from "@/components/shared/SortableList";
import TableSkeleton from "@/components/shared/TableSkeleton";
import TaskRow from "@/components/tasks/TaskRow";
import { Button } from "@/components/ui/button";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { cn } from "@/lib/utils";
import { reorderTasks } from "@/services/tasks/tasksService";
import { reorderItems } from "@/utils/shared/reorderItems";
import { showToast } from "@/utils/shared/showToast";

// "1 task", "5 tasks", "0 tasks"
function pluralize(count, noun) {
  return `${count} ${noun}${count === 1 ? "" : "s"}`;
}

// The selected day beside the calendar: its tasks, which can be dragged into order, then its client tasks and meetings
export default function CalendarDayPanel({ date, tasks, activities, isLoading, onAdd, onOpen, onEdit, onDelete }) {
  const queryClient = useQueryClient();

  // Save the new order, then reload it
  const reorderMutation = useMutation({
    mutationFn: reorderTasks,
    onError: (error) => showToast("error", error.message),
    onSettled: () => {
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.TASKS });
    },
  });

  // Show the new order at once, then save it. Only this day's tasks change
  const reorder = (ids) => {
    const { items, orderedIds } = reorderItems(tasks, ids);
    queryClient.setQueriesData({ queryKey: QUERY_KEYS.TASKS_OF_CALENDAR }, (monthTasks) =>
      monthTasks?.map((task) => items.find((item) => item.id === task.id) ?? task),
    );
    reorderMutation.mutate(orderedIds);
  };

  const total = tasks.length + activities.length;
  let count = total === 0 ? "Nothing planned" : pluralize(total, "item");
  if (isLoading) count = "Loading";

  return (
    <LoadingSkeleton loading={isLoading} className="min-h-0">
      <FadeIn as="section" className={cn(panelClassName, "flex h-[min(32rem,70dvh)] min-w-0 flex-col overflow-hidden p-4 sm:p-5 xl:h-full xl:min-h-0")}>
        <div className="flex shrink-0 items-start justify-between gap-3">
          <div className="min-w-0">
            <h2 className="text-lg leading-tight sm:text-xl">{format(date, "EEEE, d MMM yyyy")}</h2>
            <p className="mt-1 text-sm text-muted-foreground">{count}</p>
          </div>
          <Button variant="brand" className="h-10 shrink-0" onClick={onAdd}>
            <Plus aria-hidden="true" />
            Add Task
          </Button>
        </div>
        <div className="mt-4 min-h-0 flex-1 overflow-y-auto">
          {isLoading && (
            <TableSkeleton rows={3} flush cells={[["A task title goes here", "A time, priority and status"], "··"]} />
          )}
          {!isLoading && total === 0 && (
            <EmptyState
              bare
              className="rounded-xl border border-dashed border-border px-4 py-8"
              image="icon-empty-tasks"
              title="Nothing planned"
              description="Add a task for this day, or pick another date."
            />
          )}
          {!isLoading && tasks.length > 0 && (
            <SortableList ids={tasks.map((task) => task.id)} onReorder={reorder}>
              <ul className="grid grid-cols-1 gap-2.5">
                {tasks.map((task) => (
                  <TaskRow key={task.id} task={task} onOpen={onOpen} onEdit={onEdit} onDelete={onDelete} />
                ))}
              </ul>
            </SortableList>
          )}
          {!isLoading && activities.length > 0 && (
            <ul className={cn("grid grid-cols-1 gap-2.5", tasks.length > 0 && "mt-2.5")}>
              {activities.map((item) => (
                <CalendarActivityRow key={item.key} item={item} />
              ))}
            </ul>
          )}
        </div>
      </FadeIn>
    </LoadingSkeleton>
  );
}
