import { useId, useState } from "react";
import { useNavigate } from "react-router";
import { Search } from "lucide-react";

import { Input } from "@/components/ui/input";
import { Popover, PopoverAnchor, PopoverContent } from "@/components/ui/popover";
import { sidebarIcons } from "@/constants/layout/sidebarIcons";
import { cn } from "@/lib/utils";

// The search box in the header, to jump to a page
export default function HeaderSearch({ nav, placeholder }) {
  // The typed text, the matching pages and the keyboard control
  const navigate = useNavigate();
  const [query, setQuery] = useState("");
  const [focused, setFocused] = useState(false);
  const [activeIndex, setActiveIndex] = useState(0);

  const searchText = query.trim().toLowerCase();
  const results = nav.filter((item) => item.label.toLowerCase().includes(searchText));
  const open = focused && searchText.length > 0;

  function close() {
    setFocused(false);
    setQuery("");
    setActiveIndex(0);
  }

  function go(item) {
    close();
    navigate(item.to);
  }

  function onKeyDown(event) {
    if (event.key === "Escape") close();
    if (!open || results.length === 0) return;

    // The arrows go round: after the last result comes the first
    if (event.key === "ArrowDown") {
      event.preventDefault();
      setActiveIndex((activeIndex + 1) % results.length);
    }
    if (event.key === "ArrowUp") {
      event.preventDefault();
      setActiveIndex((activeIndex - 1 + results.length) % results.length);
    }
    if (event.key === "Enter") go(results[activeIndex]);
  }

  function onQueryChange(next) {
    setQuery(next);
    setFocused(true);
    setActiveIndex(0);
  }

  const listId = useId();
  const activeId = `${listId}-${activeIndex}`;

  return (
    <Popover open={open}>
      <PopoverAnchor asChild>
        <div className="relative min-w-0 flex-1 md:w-40 md:flex-none lg:w-52 xl:w-64">
          <Search
            className="pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2 text-muted-foreground"
            aria-hidden="true"
          />
          <Input
            type="search"
            role="combobox"
            value={query}
            placeholder={placeholder}
            aria-label={placeholder}
            aria-expanded={open}
            aria-controls={listId}
            aria-activedescendant={open && results.length > 0 ? activeId : undefined}
            className="h-10 bg-card pl-9"
            onChange={(event) => onQueryChange(event.target.value)}
            onFocus={() => setFocused(true)}
            onBlur={() => setFocused(false)}
            onKeyDown={onKeyDown}
          />
        </div>
      </PopoverAnchor>
      <PopoverContent
        align="end"
        className="w-(--radix-popover-trigger-width) min-w-56 p-1"
        onOpenAutoFocus={(event) => event.preventDefault()}
        onCloseAutoFocus={(event) => event.preventDefault()}
      >
        {results.length === 0 ? (
          <p className="px-3 py-4 text-center text-sm text-muted-foreground">No matching pages.</p>
        ) : (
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
                  onClick={() => go(item)}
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
        )}
      </PopoverContent>
    </Popover>
  );
}
