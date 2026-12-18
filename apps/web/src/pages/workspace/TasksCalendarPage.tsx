import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { AnimatePresence } from "framer-motion";

import DeleteTaskDialog from "@/components/tasks/DeleteTaskDialog";
import TaskDetailsSheet from "@/components/tasks/TaskDetailsSheet";
import TaskFormDialog from "@/components/tasks/TaskFormDialog";
import TasksCalendar from "@/components/tasks/TasksCalendar";
import TasksDayPanel from "@/components/tasks/TasksDayPanel";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { useCalendarNavigation } from "@/hooks/tasks/useCalendarNavigation";
import { fetchTasks } from "@/services/tasks/tasksService";
import type { Task } from "@/types/tasks/task";
import { parseDateValue, serializeDateValue } from "@/utils/shared/dateValue";
import { groupTasksByDate } from "@/utils/tasks/groupTasksByDate";

export default function TasksCalendarPage() {
  const { user } = useAuth();
  const userId = user?.id ?? "";

  // The selected day and the month, week or day on screen
  const calendar = useCalendarNavigation();

  // The open dialogs, null when closed
  const [adding, setAdding] = useState<{ date: string; time?: string } | null>(null);
  const [editing, setEditing] = useState<Task | null>(null);
  const [viewing, setViewing] = useState<Task | null>(null);
  const [deleting, setDeleting] = useState<Task | null>(null);

  // Get the tasks
  const tasks = useQuery({
    queryKey: QUERY_KEYS.TASKS_OF_USER(userId),
    queryFn: () => fetchTasks(userId),
  });

  const selectedKey = serializeDateValue(calendar.selectedDate);
  const tasksByDate = groupTasksByDate(tasks.data ?? []);

  // Add a task on a timeline hour, which also selects that day
  const addAt = (date: Date, time: string) => {
    calendar.selectDate(date);
    setAdding({ date: serializeDateValue(date), time });
  };

  // Open a task's details, which also selects its day
  const openDetails = (task: Task) => {
    const dueDate = parseDateValue(task.due_date);
    if (dueDate) calendar.selectDate(dueDate);
    setViewing(task);
  };

  // Editing and deleting can start from the details or the form, so close those first
  const openEdit = (task: Task) => {
    setViewing(null);
    setEditing(task);
  };
  const askToDelete = (task: Task) => {
    setViewing(null);
    setEditing(null);
    setDeleting(task);
  };
  const closeForm = () => {
    setAdding(null);
    setEditing(null);
  };

  // Render the tasks calendar page
  return (
    <>
      <PageHeader heading="Tasks Calendar" description="View and manage your tasks by month, week or day." />
      {tasks.isError && (
        <div className="mb-4">
          <ErrorBanner message="Couldn't load your tasks." onRetry={() => void tasks.refetch()} />
        </div>
      )}
      <div className="grid min-w-0 grid-cols-1 gap-4 xl:h-[calc(100dvh-15rem)] xl:min-h-[36rem] xl:grid-cols-[minmax(0,1.75fr)_minmax(20rem,1fr)]">
        <TasksCalendar
          isLoading={tasks.isPending}
          calendar={calendar}
          tasksByDate={tasksByDate}
          onAddAt={addAt}
          onOpenTask={openDetails}
        />
        <TasksDayPanel
          date={calendar.selectedDate}
          tasks={tasksByDate.get(selectedKey) ?? []}
          isLoading={tasks.isPending}
          onAdd={() => setAdding({ date: selectedKey })}
          onOpen={openDetails}
          onEdit={openEdit}
          onDelete={askToDelete}
        />
      </div>
      <TaskDetailsSheet task={viewing} onClose={() => setViewing(null)} onEdit={openEdit} onDelete={askToDelete} />
      <AnimatePresence>
        {(adding || editing) && (
          <TaskFormDialog
            key={editing?.id ?? "new"}
            task={editing}
            defaultDate={adding?.date ?? ""}
            defaultTime={adding?.time}
            onClose={closeForm}
            onDelete={askToDelete}
          />
        )}
      </AnimatePresence>
      <AnimatePresence>
        {deleting && <DeleteTaskDialog key={deleting.id} task={deleting} onClose={() => setDeleting(null)} />}
      </AnimatePresence>
    </>
  );
}
