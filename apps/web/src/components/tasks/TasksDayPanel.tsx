import { format } from "date-fns";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Plus } from "lucide-react";

import EmptyState from "@/components/shared/EmptyState";
import Phantom from "@/components/shared/Phantom";
import Reveal from "@/components/shared/Reveal";
import SortableList from "@/components/shared/SortableList";
import TableSkeleton from "@/components/shared/TableSkeleton";
import TaskRow from "@/components/tasks/TaskRow";
import { Button } from "@/components/ui/button";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { cn } from "@/lib/utils";
import { reorderTasks } from "@/services/tasks/tasksService";
import type { Task } from "@/types/tasks/task";
import { pluralize } from "@/utils/shared/pluralize";
import { reorderItems } from "@/utils/shared/reorderItems";
import { showToast } from "@/utils/shared/showToast";

type TasksDayPanelProps = {
  date: Date;
  tasks: Task[];
  isLoading: boolean;
  onAdd: () => void;
  onOpen: (task: Task) => void;
  onEdit: (task: Task) => void;
  onDelete: (task: Task) => void;
};

export default function TasksDayPanel({ date, tasks, isLoading, onAdd, onOpen, onEdit, onDelete }: TasksDayPanelProps) {
  const { user } = useAuth();
  const queryClient = useQueryClient();

  // Save the new order, then reload it
  const reorderMutation = useMutation({
    mutationFn: reorderTasks,
    onError: () => showToast("error", "Couldn't save the new order. Check your connection and try again."),
    onSettled: () => void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.TASKS }),
  });

  // Show the new order at once, then save it. Only this day's tasks change
  const reorder = (ids: string[]) => {
    const { items, orderedIds } = reorderItems(tasks, ids);
    queryClient.setQueryData<Task[]>(QUERY_KEYS.TASKS_OF_USER(user?.id ?? ""), (allTasks) =>
      allTasks?.map((task) => items.find((item) => item.id === task.id) ?? task),
    );
    reorderMutation.mutate(orderedIds);
  };

  const count = isLoading ? "Loading tasks" : tasks.length === 0 ? "No tasks" : pluralize(tasks.length, "task");

  return (
    <Phantom loading={isLoading} className="min-h-0">
      <Reveal as="section" className={cn(panelClassName, "flex h-[min(32rem,70dvh)] min-w-0 flex-col overflow-hidden p-4 sm:p-5 xl:h-full xl:min-h-0")}>
        <div className="flex shrink-0 items-start justify-between gap-3">
          <div className="min-w-0">
            <h2 className="text-lg leading-tight sm:text-xl">{format(date, "EEEE, d MMM yyyy")}</h2>
            <p className="mt-1 text-sm text-muted-foreground">{count}</p>
          </div>
          <Button variant="outline" className="h-10 shrink-0" onClick={onAdd}>
            <Plus aria-hidden="true" />
            Add Task
          </Button>
        </div>
        <div className="mt-4 min-h-0 flex-1 overflow-y-auto">
          {isLoading ? (
            <TableSkeleton rows={3} flush cells={[["A task title goes here", "A time, priority and status"], "··"]} />
          ) : tasks.length === 0 ? (
            <EmptyState
              bare
              className="rounded-xl border border-dashed border-border px-4 py-8"
              image="icon-empty-tasks"
              title="Nothing planned"
              description="Add a task for this day, or pick another date."
            />
          ) : (
            <ul className="grid grid-cols-1 gap-2.5">
              <SortableList ids={tasks.map((task) => task.id)} onReorder={reorder}>
                {tasks.map((task) => (
                  <TaskRow key={task.id} task={task} onOpen={onOpen} onEdit={onEdit} onDelete={onDelete} />
                ))}
              </SortableList>
            </ul>
          )}
        </div>
      </Reveal>
    </Phantom>
  );
}
