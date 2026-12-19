import { useState } from "react";
import { useNavigate } from "react-router";

// The typed text, the matching pages and the keyboard control of the header search
export function useShellNavSearch(nav) {
  const navigate = useNavigate();
  const [query, setQuery] = useState("");
  const [focused, setFocused] = useState(false);
  const [activeIndex, setActiveIndex] = useState(0);

  const needle = query.trim().toLowerCase();
  const results = nav.filter((item) => item.label.toLowerCase().includes(needle));
  const open = focused && needle.length > 0;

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

  return { query, results, open, activeIndex, setFocused, close, go, onKeyDown, onQueryChange };
}
