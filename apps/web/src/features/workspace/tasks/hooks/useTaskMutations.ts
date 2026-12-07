import { useState } from "react";

import type { TaskFormValues } from "@/features/workspace/tasks/types/components";
import { createTask, deleteTask, reorderTasks, updateTask } from "@/services/tasksService";
import type { Task } from "@/shared/types/workItems";
import { reorderItems } from "@/shared/utils/reorderItems";
import { showToast } from "@/shared/utils/showToast";

type UseTaskMutationsOptions = {
  userId: string;
  tasks: Task[];
  /** The selected day's tasks, in order; drag reordering works within them. */
  dayTasks: Task[];
  setTasks: (update: (tasks: Task[]) => Task[]) => void;
  reload: () => void;
};

/** Save, delete and reorder tasks, keeping the loaded list in step and toasting each outcome. */
export function useTaskMutations({ userId, tasks, dayTasks, setTasks, reload }: UseTaskMutationsOptions) {
  const [taskToDelete, setTaskToDelete] = useState<Task | null>(null);
  const [deleting, setDeleting] = useState(false);

  /** Throws on failure so the dialog stays open. */
  async function saveTask(taskId: string | null, values: TaskFormValues) {
    const input = {
      title: values.title.trim(),
      description: values.description.trim() || null,
      priority: values.priority,
      status: values.status,
      due_date: values.dueDate || null,
      due_time: values.dueDate ? values.dueTime || null : null,
    };
    try {
      if (taskId) {
        const updated = await updateTask(taskId, input);
        setTasks((current) => current.map((task) => (task.id === updated.id ? updated : task)));
        showToast("success", "Task updated.");
      } else {
        await createTask(userId, input);
        reload();
        showToast("success", "Task added.");
      }
    } catch (saveError) {
      console.error("Failed to save task:", saveError);
      showToast("error", "Couldn't save the task. Please try again.");
      throw saveError;
    }
  }

  async function confirmDelete() {
    if (!taskToDelete) {
      return;
    }
    setDeleting(true);
    try {
      await deleteTask(taskToDelete.id);
      setTasks((current) => current.filter((task) => task.id !== taskToDelete.id));
      setTaskToDelete(null);
      showToast("success", "Task deleted.");
    } catch (deleteError) {
      console.error("Failed to delete task:", deleteError);
      showToast("error", "Couldn't delete the task. Please try again.");
    } finally {
      setDeleting(false);
    }
  }

  /** Order is per day, so only this day's tasks are renumbered. */
  async function reorderDay(orderedIds: string[]) {
    const next = reorderItems(dayTasks, orderedIds);
    const positions = new Map(next.items.map((task) => [task.id, task.sort_order]));
    const applyOrder = (task: Task) => ({ ...task, sort_order: positions.get(task.id) ?? task.sort_order });
    const previous = tasks;
    setTasks((current) => current.map(applyOrder));
    try {
      await reorderTasks(next.orderedIds);
    } catch (reorderError) {
      console.error("Failed to save task order:", reorderError);
      setTasks(() => previous);
      showToast("error", "Couldn't save the new order. Check your connection and try again.");
    }
  }

  return { taskToDelete, setTaskToDelete, deleting, saveTask, confirmDelete, reorderDay };
}
