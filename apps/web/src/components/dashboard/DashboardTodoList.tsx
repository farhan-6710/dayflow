import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { CircleCheck, Plus } from "lucide-react";
import { AnimatePresence } from "framer-motion";

import DeleteTodoDialog from "@/components/dashboard/DeleteTodoDialog";
import TodoFormDialog from "@/components/dashboard/TodoFormDialog";
import TodoListItems from "@/components/dashboard/TodoListItems";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PanelHeading from "@/components/shared/PanelHeading";
import Phantom from "@/components/shared/Phantom";
import Reveal from "@/components/shared/Reveal";
import TableSkeleton from "@/components/shared/TableSkeleton";
import { Button } from "@/components/ui/button";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { cn } from "@/lib/utils";
import { fetchTodos } from "@/services/dashboard/todosService";
import type { Todo } from "@/types/dashboard/todo";

export default function DashboardTodoList() {
  const { user } = useAuth();
  const userId = user?.id ?? "";

  // The open dialogs, null when closed
  const [editing, setEditing] = useState<Todo | "new" | null>(null);
  const [deleting, setDeleting] = useState<Todo | null>(null);

  // Get the todos
  const todos = useQuery({
    queryKey: QUERY_KEYS.TODOS_OF_USER(userId),
    queryFn: () => fetchTodos(userId),
  });

  // Deleting from the edit dialog closes it and asks first
  const askToDelete = (todo: Todo) => {
    setEditing(null);
    setDeleting(todo);
  };

  return (
    <Phantom loading={todos.isPending}>
      <Reveal as="section" className={cn(panelClassName, "flex h-full min-w-0 flex-col p-4 sm:p-5")}>
        <PanelHeading
          icon={CircleCheck}
          title="Todo list"
          action={
            <Button className="h-10" onClick={() => setEditing("new")}>
              <Plus aria-hidden="true" />
              Add
            </Button>
          }
        />
        {todos.isError && (
          <div className="mt-3">
            <ErrorBanner message="Couldn't load your todos." onRetry={() => void todos.refetch()} />
          </div>
        )}
        {todos.isPending && (
          <TableSkeleton rows={3} flush cells={[["A todo title goes here", "A short description of it"], "··"]} />
        )}
        {todos.data && <TodoListItems todos={todos.data} onEdit={setEditing} onDelete={askToDelete} />}
        <AnimatePresence>
          {editing && (
            <TodoFormDialog
              key={editing === "new" ? "new" : editing.id}
              todo={editing === "new" ? null : editing}
              onClose={() => setEditing(null)}
              onDelete={askToDelete}
            />
          )}
        </AnimatePresence>
        <AnimatePresence>
          {deleting && <DeleteTodoDialog key={deleting.id} todo={deleting} onClose={() => setDeleting(null)} />}
        </AnimatePresence>
      </Reveal>
    </Phantom>
  );
}
