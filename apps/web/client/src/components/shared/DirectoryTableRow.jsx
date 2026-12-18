import { useNavigate } from "react-router";

import { cn } from "@/lib/utils";

// The whole row opens `to`. Use `stopDirectoryRowNav` on action buttons and links inside it.
export default function DirectoryTableRow({ to, label, className, ref, style, children }) {
  const navigate = useNavigate();

  const onKeyDown = (event) => {
    // Only when the row itself has focus, so nested buttons keep their own keys.
    if (event.target === event.currentTarget && (event.key === "Enter" || event.key === " ")) {
      event.preventDefault();
      navigate(to);
    }
  };

  return (
    <div
      ref={ref}
      style={style}
      role="link"
      tabIndex={0}
      aria-label={label}
      onClick={() => navigate(to)}
      onKeyDown={onKeyDown}
      className={cn(
        "relative cursor-pointer border-b border-border bg-card px-3 py-2.5 transition-colors outline-none last:border-b-0 hover:bg-accent focus-visible:bg-accent focus-visible:ring-[3px] focus-visible:ring-ring/50 focus-visible:ring-inset md:py-1",
        className,
      )}
    >
      {children}
    </div>
  );
}
