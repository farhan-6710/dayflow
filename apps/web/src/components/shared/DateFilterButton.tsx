import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";

type DateFilterButtonProps = {
  label: string;
  active: boolean;
  onClick: () => void;
};

export default function DateFilterButton({ label, active, onClick }: DateFilterButtonProps) {
  return (
    <Button
      type="button"
      variant="ghost"
      size="sm"
      aria-pressed={active}
      onClick={onClick}
      className={cn(
        "h-8 shrink-0 rounded-md px-3 text-sm whitespace-nowrap transition-colors outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50",
        "hover:text-inherit dark:hover:bg-accent",
        active
          ? "bg-primary text-primary-foreground hover:bg-primary! hover:text-primary-foreground"
          : "hover:bg-accent",
      )}
    >
      {label}
    </Button>
  );
}
