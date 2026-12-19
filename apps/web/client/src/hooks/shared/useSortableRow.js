import { useSortable } from "@dnd-kit/sortable";
import { CSS } from "@dnd-kit/utilities";

// Makes a table or list row draggable
export function useSortableRow(id) {
  const { attributes, listeners, setNodeRef, transform, transition, isDragging } = useSortable({ id });

  return {
    setNodeRef,
    isDragging,
    style: { transform: CSS.Transform.toString(transform), transition },
    handleProps: { ...attributes, ...listeners },
  };
}
