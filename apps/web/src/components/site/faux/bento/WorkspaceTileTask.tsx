import FauxCheck from "@/components/site/faux/FauxCheck";
import FauxPill from "@/components/site/faux/FauxPill";
import { cn } from "@/lib/utils";

export default function WorkspaceTileTask({ title, done, due }: { title: string; done: boolean; due?: string }) {
  return (
    <div className="flex items-center gap-2.5 rounded-md px-2.5 py-2">
      <FauxCheck done={done} />
      <span className={cn("truncate text-[13px] transition-colors duration-300", done ? "text-muted-foreground line-through" : "text-foreground")}>
        {title}
      </span>
      {due && <FauxPill className="ml-auto">{due}</FauxPill>}
    </div>
  );
}
