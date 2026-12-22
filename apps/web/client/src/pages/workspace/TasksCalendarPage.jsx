import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { AnimatePresence } from "framer-motion";

import DeleteTaskDialog from "@/components/tasks/DeleteTaskDialog";
import TaskClientFilter from "@/components/tasks/TaskClientFilter";
import TaskDetailsSheet from "@/components/tasks/TaskDetailsSheet";
import TaskFormDialog from "@/components/tasks/TaskFormDialog";
import TasksCalendar from "@/components/tasks/TasksCalendar";
import TasksDayPanel from "@/components/tasks/TasksDayPanel";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useCalendarNavigation } from "@/hooks/tasks/useCalendarNavigation";
import { fetchTasks } from "@/services/tasks/tasksService";
import { parseDateValue, serializeDateValue } from "@/utils/shared/dateValue";
import { groupTasksByDate } from "@/utils/tasks/groupTasksByDate";

// The tasks calendar, with the tasks of the selected day beside it
export default function TasksCalendarPage() {
  // The selected day and the month, week or day on screen
  const calendar = useCalendarNavigation();

  // The client shown ("" for all), and the open dialogs (null when closed)
  const [clientId, setClientId] = useState("");
  const [adding, setAdding] = useState(null);
  const [editing, setEditing] = useState(null);
  const [viewing, setViewing] = useState(null);
  const [deleting, setDeleting] = useState(null);

  // Fetch the tasks using the tasks API
  const tasks = useQuery({
    queryKey: QUERY_KEYS.TASKS,
    queryFn: fetchTasks,
  });

  const selectedKey = serializeDateValue(calendar.selectedDate);
  const tasksByDate = groupTasksByDate((tasks.data ?? []).filter((task) => !clientId || task.client_id === clientId));

  // Add a task on a timeline hour, which also selects that day
  const addAt = (date, time) => {
    calendar.selectDate(date);
    setAdding({ date: serializeDateValue(date), time });
  };

  // Open a task's details, which also selects its day
  const openDetails = (task) => {
    const dueDate = parseDateValue(task.due_date);
    if (dueDate) calendar.selectDate(dueDate);
    setViewing(task);
  };

  // Editing and deleting can start from the details or the form, so close those first
  const openEdit = (task) => {
    setViewing(null);
    setEditing(task);
  };
  const askToDelete = (task) => {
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
      <PageHeader
        heading="Tasks Calendar"
        description="View and manage your tasks by month, week or day."
        actions={<TaskClientFilter value={clientId} onChange={setClientId} />}
      />
      {tasks.isError && (
        <div className="mb-4">
          <ErrorBanner message="Couldn't load your tasks." onRetry={() => tasks.refetch()} />
        </div>
      )}
      {!tasks.isLoadingError && (
        <div className="grid min-w-0 grid-cols-1 gap-4 xl:h-[calc(100dvh-17rem)] xl:min-h-[36rem] xl:grid-cols-[minmax(0,1.75fr)_minmax(20rem,1fr)]">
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
      )}
      <TaskDetailsSheet task={viewing} onClose={() => setViewing(null)} onEdit={openEdit} onDelete={askToDelete} />
      <AnimatePresence>
        {(adding || editing) && (
          <TaskFormDialog
            key={editing?.id ?? "new"}
            task={editing}
            defaultDate={adding?.date ?? ""}
            defaultTime={adding?.time}
            defaultClientId={clientId}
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
