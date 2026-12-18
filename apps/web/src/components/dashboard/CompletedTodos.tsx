import { useState } from "react";
import { ChevronDown } from "lucide-react";

import TodoRow from "@/components/dashboard/TodoRow";
import SortableList from "@/components/shared/SortableList";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import type { Todo } from "@/types/dashboard/todo";

type CompletedTodosProps = {
  todos: Todo[];
  onEdit: (todo: Todo) => void;
  onDelete: (todo: Todo) => void;
};

// "Completed (3)" under the todo list, closed until it is clicked
export default function CompletedTodos({ todos, onEdit, onDelete }: CompletedTodosProps) {
  const [open, setOpen] = useState(false);

  return (
    <div className="mt-2">
      <Button
        variant="ghost"
        className="h-10 w-full justify-between font-normal text-muted-foreground"
        aria-expanded={open}
        onClick={() => setOpen(!open)}
      >
        Completed ({todos.length})
        <ChevronDown className={cn("transition-transform", open && "rotate-180")} aria-hidden="true" />
      </Button>
      {open && (
        <ul>
          {/* TodoRow needs a sortable list around it, but completed todos cannot be dragged */}
          <SortableList ids={[]} onReorder={() => undefined}>
            {todos.map((todo) => (
              <TodoRow key={todo.id} todo={todo} onEdit={onEdit} onDelete={onDelete} />
            ))}
          </SortableList>
        </ul>
      )}
    </div>
  );
}
