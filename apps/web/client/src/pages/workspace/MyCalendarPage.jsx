import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { AnimatePresence } from "framer-motion";
import { useNavigate } from "react-router";

import CalendarClientFilter from "@/components/my-calendar/CalendarClientFilter";
import CalendarDayPanel from "@/components/my-calendar/CalendarDayPanel";
import MyCalendar from "@/components/my-calendar/MyCalendar";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import DeleteTaskDialog from "@/components/tasks/DeleteTaskDialog";
import TaskDetailsSheet from "@/components/tasks/TaskDetailsSheet";
import TaskFormDialog from "@/components/tasks/TaskFormDialog";
import { buildProjectPath } from "@/constants/routes/workspaceRoutes";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useCalendarNavigation } from "@/hooks/my-calendar/useCalendarNavigation";
import { fetchActivities } from "@/services/client-activities/activitiesService";
import { fetchTasks } from "@/services/tasks/tasksService";
import { groupByDate, toCalendarItems } from "@/utils/my-calendar/calendarItems";
import { parseDateValue, serializeDateValue } from "@/utils/shared/dateValue";

// My Calendar: the user's tasks, and the client tasks and meetings of their projects, with the selected day beside it
export default function MyCalendarPage() {
  const navigate = useNavigate();
  // The selected day and the month, week or day on screen
  const calendar = useCalendarNavigation();

  // The client shown ("" for all), and the open dialogs (null when closed)
  const [clientId, setClientId] = useState("");
  const [adding, setAdding] = useState(null);
  const [editing, setEditing] = useState(null);
  const [viewing, setViewing] = useState(null);
  const [deleting, setDeleting] = useState(null);

  // Fetch the tasks using the tasks API, and the client tasks and meetings using the activities API
  const tasks = useQuery({ queryKey: QUERY_KEYS.TASKS, queryFn: fetchTasks });
  const activities = useQuery({ queryKey: QUERY_KEYS.ACTIVITIES_ALL, queryFn: fetchActivities });

  const items = toCalendarItems(tasks.data ?? [], activities.data ?? { tasks: [], meetings: [] });
  const itemsByDate = groupByDate(items.filter((item) => !clientId || item.clientId === clientId));
  const selectedKey = serializeDateValue(calendar.selectedDate);
  const dayItems = itemsByDate.get(selectedKey) ?? [];
  const isLoading = tasks.isPending || activities.isPending;

  // Add a task on a timeline hour, which also selects that day
  const addAt = (date, time) => {
    calendar.selectDate(date);
    setAdding({ date: serializeDateValue(date), time });
  };

  // A task opens its details and selects its day. A client task or meeting opens its project
  const openItem = (item) => {
    if (item.kind !== "task") return navigate(buildProjectPath(item.projectId));
    const dueDate = parseDateValue(item.date);
    if (dueDate) calendar.selectDate(dueDate);
    setViewing(item.source);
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

  // Render My Calendar
  return (
    <>
      <PageHeader
        heading="My Calendar"
        description="Your tasks, client tasks and meetings by month, week or day."
        actions={<CalendarClientFilter value={clientId} onChange={setClientId} />}
      />
      {(tasks.isError || activities.isError) && (
        <div className="mb-4">
          <ErrorBanner message="Couldn't load your calendar." onRetry={() => (tasks.refetch(), activities.refetch())} />
        </div>
      )}
      {!tasks.isLoadingError && !activities.isLoadingError && (
        <div className="grid min-w-0 grid-cols-1 gap-4 xl:h-[calc(100dvh-17rem)] xl:min-h-[36rem] xl:grid-cols-[minmax(0,1.75fr)_minmax(20rem,1fr)]">
          <MyCalendar isLoading={isLoading} calendar={calendar} itemsByDate={itemsByDate} onAddAt={addAt} onOpenItem={openItem} />
          <CalendarDayPanel
            date={calendar.selectedDate}
            tasks={dayItems.filter((item) => item.kind === "task").map((item) => item.source)}
            activities={dayItems.filter((item) => item.kind !== "task")}
            isLoading={isLoading}
            onAdd={() => setAdding({ date: selectedKey })}
            onOpen={setViewing}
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
