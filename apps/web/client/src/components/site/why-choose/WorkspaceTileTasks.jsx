import PreviewBadge from "@/components/site/previews/PreviewBadge";
import PreviewCheckbox from "@/components/site/previews/PreviewCheckbox";
import PreviewTextLine from "@/components/site/previews/PreviewTextLine";
import { cn } from "@/lib/utils";

function WorkspaceTileTask({ title, done, due }) {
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

// The tasks in the large tile. checked: the second one is ticked
export default function WorkspaceTileTasks({ checked }) {
  return (
    <div className="-mx-2.5 grid content-start">
      <WorkspaceTileTask title="Homepage moodboard" done />
      <WorkspaceTileTask title="Typography pass" done={checked} />
      <WorkspaceTileTask title="Send invoice" done={false} due="Fri" />
      {["46%", "58%"].map((width) => (
        <div key={width} className="flex items-center gap-2.5 px-2.5 py-2.5">
          <span className="size-4 flex-none rounded-full border border-muted-foreground/25" />
          <PreviewTextLine width={width} />
        </div>
      ))}
    </div>
  );
}
