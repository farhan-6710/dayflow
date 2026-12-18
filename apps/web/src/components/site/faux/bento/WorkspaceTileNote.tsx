import FauxBar from "@/components/site/faux/FauxBar";

export default function WorkspaceTileNote({ title, lines }: { title?: string; lines: string[] }) {
  return (
    <div className="rounded-md border border-border bg-background px-3 py-2.5">
      {title ? <div className="truncate font-serif text-xs text-foreground">{title}</div> : <FauxBar width="58%" className="h-2 bg-muted-foreground/30" />}
      <div className="mt-2 grid gap-1.5">
        {lines.map((width) => (
          <FauxBar key={width} width={width} />
        ))}
      </div>
    </div>
  );
}
