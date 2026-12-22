import { FileText } from "lucide-react";

import { NOTES_GRID_CLASS, notesColumns } from "@/constants/projects/projectsTable";
import DataTable from "@/components/shared/DataTable";
import PageHeader from "@/components/shared/PageHeader";
import PanelHeading from "@/components/shared/PanelHeading";
import LoadingSkeleton from "@/components/shared/LoadingSkeleton";
import TableSkeleton from "@/components/shared/TableSkeleton";

// The project page's shape while it loads
export default function ProjectDetailSkeleton() {
  return (
    <LoadingSkeleton>
      <div className="grid min-w-0 grid-cols-1 gap-4">
        <div className="border-b border-border pb-2">
          <div className="h-8 w-96 max-w-full rounded-md" />
        </div>
        <div className="grid min-w-0 items-start gap-4 xl:grid-cols-[minmax(0,1fr)_24rem]">
          <PageHeader
            leading={<div className="size-14 rounded-full" />}
            heading="A project name"
            description="The client, the dates and what is inside"
            actions={<div className="h-10 w-40 rounded-lg" />}
          />
          <div className="grid min-w-0 gap-4">
            <DataTable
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
    </LoadingSkeleton>
  );
}
