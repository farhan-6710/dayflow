/** A small soft orange label: when something is due, or its place in a list. */
export default function SoftChip({ children }) {
  return (
    <span className="inline-flex h-6 w-fit shrink-0 items-center rounded-full bg-brand-soft px-2.5 text-xs text-brand-text tabular-nums">
      {children}
    </span>
  );
}
