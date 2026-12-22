import PageHeader from "@/components/shared/PageHeader";
import LoadingSkeleton from "@/components/shared/LoadingSkeleton";
import TableSkeleton from "@/components/shared/TableSkeleton";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { cn } from "@/lib/utils";

// The note page's shape while it loads
export default function ProjectNoteSkeleton() {
  return (
    <LoadingSkeleton>
      <PageHeader
        leading={<div className="size-14 rounded-full" />}
        heading="A note title"
        description="Active, the client it's for, and when it changed"
      />
      <div className="grid min-w-0 items-start gap-4 xl:grid-cols-[minmax(0,1fr)_22rem]">
        <div className={cn(panelClassName, "flex min-h-[36rem] min-w-0 flex-col")}>
          <div className="flex items-end justify-between gap-2 border-b border-border px-3 pt-2 pb-2 sm:px-5">
            <div className="h-8 w-48 rounded-md" />
            <div className="h-10 w-64 rounded-lg" />
          </div>
          <div className="mx-auto grid w-full max-w-3xl justify-items-start gap-3 px-5 py-8 sm:px-10 sm:py-10">
            <span className="font-heading text-4xl">A note title</span>
            <span className="text-sm">The first line of the note goes here, and it runs on for a while.</span>
            <span className="text-sm">The second line of the note goes here.</span>
          </div>
        </div>
        <div className="grid min-w-0 gap-4">
          <TableSkeleton rows={3} panel title="Note Details" cells={["A label", "A value here"]} />
          <TableSkeleton rows={2} panel title="Reference Links" cells={[["A link label", "https://example.com/a-page"], "··"]} />
        </div>
      </div>
    </LoadingSkeleton>
  );
}
