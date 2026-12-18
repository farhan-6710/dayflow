import { useMutation, useQueryClient } from "@tanstack/react-query";

import CompletedTodos from "@/components/dashboard/CompletedTodos";
import TodoRow from "@/components/dashboard/TodoRow";
import EmptyState from "@/components/shared/EmptyState";
import SortableList from "@/components/shared/SortableList";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { reorderTodos } from "@/services/dashboard/todosService";
import type { Todo } from "@/types/dashboard/todo";
import { reorderItems } from "@/utils/shared/reorderItems";
import { showToast } from "@/utils/shared/showToast";

type TodoListItemsProps = {
  todos: Todo[];
  onEdit: (todo: Todo) => void;
  onDelete: (todo: Todo) => void;
};

// Open todos first, in the order they were dragged into, then the completed ones
export default function TodoListItems({ todos, onEdit, onDelete }: TodoListItemsProps) {
  const { user } = useAuth();
  const queryClient = useQueryClient();

  // Save the new order, then reload it
  const reorderMutation = useMutation({
    mutationFn: reorderTodos,
    onError: () => showToast("error", "Couldn't save the new order. Check your connection and try again."),
    onSettled: () => void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.TODOS }),
  });

  // Show the new order at once, then save it
  const reorder = (ids: string[]) => {
    const { items, orderedIds } = reorderItems(todos, ids);
    queryClient.setQueryData(QUERY_KEYS.TODOS_OF_USER(user?.id ?? ""), items);
    reorderMutation.mutate(orderedIds);
  };

  // If there are no todos, say so in the middle of the panel
  if (todos.length === 0) {
    return (
      <div className="flex flex-1 items-center justify-center">
        <EmptyState
          bare
          className="px-2 py-6"
          image="icon-empty-todos"
          title="Nothing on your list"
          description="Add quick things to remember that don't need a date."
        />
      </div>
    );
  }

  const openTodos = todos.filter((todo) => todo.status === "pending");
  const completedTodos = todos.filter((todo) => todo.status === "completed");

  return (
    <>
      <ul className="mt-2">
        <SortableList ids={openTodos.map((todo) => todo.id)} onReorder={reorder}>
          {openTodos.map((todo) => (
            <TodoRow key={todo.id} todo={todo} onEdit={onEdit} onDelete={onDelete} />
          ))}
        </SortableList>
      </ul>
      {completedTodos.length > 0 && <CompletedTodos todos={completedTodos} onEdit={onEdit} onDelete={onDelete} />}
    </>
  );
}
