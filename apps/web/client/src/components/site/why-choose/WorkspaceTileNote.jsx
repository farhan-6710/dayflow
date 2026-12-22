import PreviewTextLine from "@/components/site/previews/PreviewTextLine";

export default function WorkspaceTileNote({ title, lines }) {
  return (
    <div className="rounded-md border border-border bg-background px-3 py-2.5">
      {title ? <div className="truncate font-serif text-xs text-foreground">{title}</div> : <PreviewTextLine width="58%" className="h-2 bg-muted-foreground/30" />}
      <div className="mt-2 grid gap-1.5">
        {lines.map((width) => (
          <PreviewTextLine key={width} width={width} />
        ))}
      </div>
    </div>
  );
}
