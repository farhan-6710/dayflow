import type { CSSProperties, KeyboardEvent, ReactNode, Ref } from "react";
import { useNavigate } from "react-router";

import { cn } from "@/lib/utils";

type DirectoryTableRowProps = {
  to?: string;
  onActivate?: () => void;
  label: string;
  className?: string;
  ref?: Ref<HTMLDivElement>;
  style?: CSSProperties;
  children: ReactNode;
};

/**
 * The whole row opens `to` (or runs `onActivate`). Use `stopDirectoryRowNav`
 * on action buttons and links inside it.
 */
export default function DirectoryTableRow({ to, onActivate, label, className, ref, style, children }: DirectoryTableRowProps) {
  const navigate = useNavigate();

  const activate = () => {
    if (to) {
      void navigate(to);
    } else {
      onActivate?.();
    }
  };

  const onKeyDown = (event: KeyboardEvent<HTMLDivElement>) => {
    // Only when the row itself has focus, so nested buttons keep their own keys.
    if (event.target === event.currentTarget && (event.key === "Enter" || event.key === " ")) {
      event.preventDefault();
      activate();
    }
  };

  return (
    <div
      ref={ref}
      style={style}
      role={to ? "link" : "button"}
      tabIndex={0}
      aria-label={label}
      onClick={activate}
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
