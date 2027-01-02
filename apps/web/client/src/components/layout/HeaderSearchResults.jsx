import { sidebarIcons } from "@/constants/layout/sidebarIcons";
import { cn } from "@/lib/utils";

// The pages that match the header search. `activeIndex` is the one the arrow keys are on
export default function HeaderSearchResults({ results, activeIndex, listId, onChoose }) {
  if (results.length === 0) {
    return <p className="px-3 py-4 text-center text-sm text-muted-foreground">No matching pages.</p>;
  }

  return (
    <ul id={listId} role="listbox" aria-label="Pages">
      {results.map((item, index) => {
        const Icon = sidebarIcons[item.icon];
        return (
          <li
            key={item.to}
            id={`${listId}-${index}`}
            role="option"
            aria-selected={index === activeIndex}
            // Keeps focus in the input, so blur doesn't close the list before the click lands.
            onMouseDown={(event) => event.preventDefault()}
            onClick={() => onChoose(item)}
            className={cn(
              "flex h-10 cursor-pointer items-center gap-2.5 rounded-md px-2.5 text-sm",
              index === activeIndex && "bg-accent text-accent-foreground",
            )}
          >
            <Icon className="size-4 shrink-0 text-muted-foreground" aria-hidden="true" />
            <span className="truncate">{item.label}</span>
          </li>
        );
      })}
    </ul>
  );
}
