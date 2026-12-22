import PreviewCheckbox from "@/components/site/previews/PreviewCheckbox";
import PreviewBadge from "@/components/site/previews/PreviewBadge";
import { cn } from "@/lib/utils";

export default function WorkspaceTileTask({ title, done, due }) {
  return (
    <div className="flex items-center gap-2.5 rounded-md px-2.5 py-2">
      <PreviewCheckbox done={done} />
      <span className={cn("truncate text-[13px] transition-colors duration-300", done ? "text-muted-foreground line-through" : "text-foreground")}>
        {title}
      </span>
      {due && <PreviewBadge className="ml-auto">{due}</PreviewBadge>}
    </div>
  );
}
