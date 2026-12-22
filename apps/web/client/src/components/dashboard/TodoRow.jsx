import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Pencil, Trash2 } from "lucide-react";

import DragHandle from "@/components/shared/DragHandle";
import RowActionsMenu from "@/components/shared/RowActionsMenu";
import { Checkbox } from "@/components/ui/checkbox";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useSortableRow } from "@/hooks/shared/useSortableRow";
import { cn } from "@/lib/utils";
import { updateTodoStatus } from "@/services/dashboard/todosService";
import { showToast } from "@/utils/shared/showToast";

/** A small soft orange label: when something is due, or its place in a list. */
function SoftChip({ children }) {
  return (
    <span className="inline-flex h-6 w-fit shrink-0 items-center rounded-full bg-brand-soft px-2.5 text-xs text-brand-text tabular-nums">
      {children}
    </span>
  );
}

// One todo, with its checkbox and menu
// position: its place in the order the todos were dragged into. Left out for a completed one
export default function TodoRow({ todo, position, onEdit, onDelete }) {
  const queryClient = useQueryClient();
  const { setNodeRef, style, handleProps, isDragging } = useSortableRow(todo.id);

  const isDone = todo.status === "completed";
  const checkboxId = `todo-${todo.id}`;

  // Tick or untick the todo. The list changes at once, then reloads the saved state
  const toggleMutation = useMutation({
    mutationFn: (status) => updateTodoStatus(todo.id, { status }),
    onMutate: (status) => {
      queryClient.setQueryData(QUERY_KEYS.TODOS, (todos) =>
        todos?.map((item) => (item.id === todo.id ? { ...item, status } : item)),
      );
    },
    onSuccess: (updated) =>
      showToast("success", updated.status === "completed" ? "Todo completed." : "Todo reopened."),
    onError: (error) => showToast("error", error.message),
    onSettled: () => {
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.TODOS });
    },
  });

  // Only open todos can be dragged into a new order
  return (
    <li
      ref={isDone ? undefined : setNodeRef}
      style={isDone ? undefined : style}
      className={cn(
        "relative flex items-center gap-1 border-b border-border py-1 last:border-b-0",
        isDragging && "z-10 opacity-70 bg-card",
      )}
    >
      {!isDone && <DragHandle label={`Reorder ${todo.title}`} handleProps={handleProps} />}
      <label htmlFor={checkboxId} className="flex min-h-10 min-w-0 flex-1 cursor-pointer items-center gap-2.5 py-1">
        <Checkbox
          id={checkboxId}
          checked={isDone}
          onCheckedChange={() => toggleMutation.mutate(isDone ? "pending" : "completed")}
        />
        <span className="min-w-0">
          <span className={cn("block break-words", isDone && "text-muted-foreground line-through")}>{todo.title}</span>
          {todo.description && (
            <span className="line-clamp-2 text-sm break-words text-muted-foreground">{todo.description}</span>
          )}
        </span>
      </label>
      {position && <SoftChip>{position}</SoftChip>}
      <RowActionsMenu
        label={`Actions for ${todo.title}`}
        actions={[
          { label: "Edit", icon: Pencil, onSelect: () => onEdit(todo) },
          { label: "Delete", icon: Trash2, destructive: true, onSelect: () => onDelete(todo) },
        ]}
      />
    </li>
  );
}
