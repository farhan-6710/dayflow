import { useCallback, useMemo, useState } from "react";

import { useCalendarNavigation } from "@/features/workspace/tasks/hooks/useCalendarNavigation";
import { useTaskMutations } from "@/features/workspace/tasks/hooks/useTaskMutations";
import { fetchTasks } from "@/services/tasksService";
import { useAuth } from "@/shared/hooks/useAuth";
import { useLoadData } from "@/shared/hooks/useLoadData";
import type { Task } from "@/shared/types/workItems";
import { parseDateValue, serializeDateValue } from "@/shared/utils/dateValue";

/** Dated tasks by `yyyy-MM-dd`, each day in its saved order. */
function groupTasksByDate(tasks: Task[]): Map<string, Task[]> {
  const byDate = new Map<string, Task[]>();
  for (const task of tasks) {
    if (task.due_date) {
      byDate.set(task.due_date, [...(byDate.get(task.due_date) ?? []), task]);
    }
  }
  for (const dayTasks of byDate.values()) {
    dayTasks.sort((a, b) => a.sort_order - b.sort_order || a.created_at.localeCompare(b.created_at));
  }
  return byDate;
}

/** The tasks calendar page: navigation, the loaded tasks, dialogs and task changes. */
export function useTasksCalendar() {
  const { user } = useAuth();
  const userId = user?.id;
  const navigation = useCalendarNavigation();
  const { selectDate, selectedDate, selectedKey } = navigation;
  const [dialogOpen, setDialogOpen] = useState(false);
  const [editingTask, setEditingTask] = useState<Task | null>(null);
  const [detailTask, setDetailTask] = useState<Task | null>(null);
  // Set when adding from a timeline hour. The URL updates a moment later, so the form can't read the date from it.
  const [createAt, setCreateAt] = useState<{ date: string; time: string } | null>(null);

  const loader = useCallback(() => fetchTasks(userId ?? ""), [userId]);
  const { data, loading, error, reload, setData } = useLoadData(userId ? loader : null, "Couldn't load your tasks.");
  const tasksByDate = useMemo(() => groupTasksByDate(data ?? []), [data]);
  const selectedTasks = tasksByDate.get(selectedKey) ?? [];

  const mutations = useTaskMutations({
    userId: userId ?? "",
    tasks: data ?? [],
    dayTasks: selectedTasks,
    setTasks: setData,
    reload,
  });

  function openCreate() {
    setEditingTask(null);
    setCreateAt(null);
    setDialogOpen(true);
  }

  function openCreateAt(date: Date, time: string) {
    selectDate(date);
    setEditingTask(null);
    setCreateAt({ date: serializeDateValue(date), time });
    setDialogOpen(true);
  }

  function openEdit(task: Task) {
    setEditingTask(task);
    setDialogOpen(true);
  }

  function openDetails(task: Task) {
    if (task.due_date) {
      selectDate(parseDateValue(task.due_date) ?? selectedDate);
    }
    setDetailTask(task);
  }

  return {
    ...navigation,
    ...mutations,
    createAt,
    openCreateAt,
    detailTask,
    openDetails,
    closeDetails: () => setDetailTask(null),
    tasksByDate,
    selectedTasks,
    loading,
    error,
    reload,
    dialogOpen,
    setDialogOpen,
    editingTask,
    openCreate,
    openEdit,
  };
}
