import ExpandingRow from "@/components/site/previews/ExpandingRow";
import PreviewAvatar from "@/components/site/previews/PreviewAvatar";
import PreviewTextLine from "@/components/site/previews/PreviewTextLine";
import PreviewBadge from "@/components/site/previews/PreviewBadge";

export default function ClientsScene({ step }) {
  return (
    <div className="grid w-full gap-1">
      <ExpandingRow show={step >= 1}>
        <div className="flex items-center gap-2 rounded-md bg-card px-2 py-1.5 shadow-xs">
          <PreviewAvatar initials="PC" tone="green" className="size-6 text-[10px]" />
          <span className="truncate text-[13px] text-foreground">Pine &amp; Co.</span>
          <PreviewBadge tone="accent" className="ml-auto">New</PreviewBadge>
        </div>
      </ExpandingRow>
      {["62%", "48%"].map((width) => (
        <div key={width} className="flex items-center gap-2 px-2 py-1.5">
          <span className="size-6 flex-none rounded-full bg-muted-foreground/15" />
          <PreviewTextLine width={width} />
        </div>
      ))}
    </div>
  );
}
