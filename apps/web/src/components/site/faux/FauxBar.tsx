import { cn } from "@/lib/utils";

/** Placeholder line standing in for text the story is not about. */
export default function FauxBar({ width, className }: { width: string; className?: string }) {
  return <span className={cn("block h-1.5 rounded-full bg-muted-foreground/20", className)} style={{ width }} />;
}
