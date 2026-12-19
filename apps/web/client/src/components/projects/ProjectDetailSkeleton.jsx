import { FileText } from "lucide-react";

import ActivitySummaryStats from "@/components/client-activities/ActivitySummaryStats";
import { NOTES_GRID_CLASS, notesColumns } from "@/constants/projects/directory";
import DirectoryTable from "@/components/shared/DirectoryTable";
import PageHeader from "@/components/shared/PageHeader";
import PanelHeading from "@/components/shared/PanelHeading";
import Phantom from "@/components/shared/Phantom";
import TableSkeleton from "@/components/shared/TableSkeleton";

// The project page's shape while it loads
export default function ProjectDetailSkeleton() {
  return (
    <Phantom>
      <PageHeader
        leading={<div className="size-14 rounded-full" />}
        heading="A project name"
        description="Active, the client it's for, and when it changed"
        actions={<div className="h-10 w-40 rounded-lg" />}
      />
      <div className="grid min-w-0 grid-cols-1 gap-4">
        <div className="border-b border-border pb-2">
          <div className="h-8 w-96 max-w-full rounded-md" />
        </div>
        <ActivitySummaryStats activities={undefined} />
        <div className="grid min-w-0 items-start gap-4 xl:grid-cols-[minmax(0,1fr)_24rem]">
          <TableSkeleton rows={4} panel title="Project Details" cells={["A label", "A value here"]} />
          <div className="grid min-w-0 gap-4">
            <DirectoryTable
              title={<PanelHeading icon={FileText} title="Notes" />}
              gridClass={NOTES_GRID_CLASS}
              columns={notesColumns}
              isLoading
              loadingRows={3}
              action={<div className="h-10 w-28 rounded-lg" />}
              headerAside={<div className="h-10 w-full rounded-lg" />}
            />
            <TableSkeleton rows={2} panel title="Reference Links" cells={[["A link label", "https://example.com/a-page"], "··"]} />
          </div>
        </div>
      </div>
    </Phantom>
  );
}
