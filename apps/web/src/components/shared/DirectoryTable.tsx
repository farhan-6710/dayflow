import type { ReactNode } from "react";

import DirectoryTableColumnLabel from "@/components/shared/DirectoryTableColumnLabel";
import EmptyState from "@/components/shared/EmptyState";
import Phantom from "@/components/shared/Phantom";
import Reveal from "@/components/shared/Reveal";
import TableSkeleton from "@/components/shared/TableSkeleton";
import type { DayflowImageName } from "@/constants/shared/dayflowImages";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { LIST_LOADING_ROWS } from "@/hooks/shared/usePagination";
import { cn } from "@/lib/utils";
import type { DirectoryTableColumn } from "@/types/shared/directoryTable";

type DirectoryTableProps = {
  title?: ReactNode;
  description?: string;
  /** `md:grid-cols-[...]` class, shared by the header and the rows. */
  gridClass: string;
  columns: DirectoryTableColumn[];
  isLoading?: boolean;
  loadingRows?: number;
  isEmpty: boolean;
  emptyTitle: string;
  emptyDescription: ReactNode;
  emptyImage?: DayflowImageName;
  emptyAction?: ReactNode;
  /** Sits opposite the title, for the list's main action. */
  action?: ReactNode;
  /** Search and filters, on their own row under the title. */
  headerAside?: ReactNode;
  /** Pagination, under the rows. */
  footer?: ReactNode;
  children: ReactNode;
};

/** List screen: grid table from `md` up. Below that the column header hides and rows stack as cards. */
export default function DirectoryTable({
  title,
  description,
  gridClass,
  columns,
  isLoading = false,
  loadingRows = LIST_LOADING_ROWS,
  isEmpty,
  emptyTitle,
  emptyDescription,
  emptyImage,
  emptyAction,
  action,
  headerAside,
  footer,
  children,
}: DirectoryTableProps) {
  return (
    <Phantom loading={isLoading}>
      <Reveal as="section" className={cn(panelClassName, "grid min-w-0 gap-4 overflow-hidden p-4 sm:p-5")}>
        {(title || action) && (
          <div className="flex items-center justify-between gap-3">
            <div className="min-w-0">
              {typeof title === "string" ? <h2 className="text-xl">{title}</h2> : title}
              {description && <p className="mt-0.5 text-sm text-muted-foreground">{description}</p>}
            </div>
            {action && <div className="shrink-0">{action}</div>}
          </div>
        )}
        {headerAside}

        <div className="min-w-0">
          {(isLoading || !isEmpty) && (
            <div
              className={cn(
                "hidden items-center gap-4 border-b border-border px-3 pb-2.5 text-sm text-muted-foreground md:grid",
                gridClass,
              )}
            >
              {columns.map((column, index) => (
                <div
                  key={index}
                  className={cn(column.align === "right" && "text-right", column.align === "center" && "text-center", column.className)}
                >
                  <DirectoryTableColumnLabel column={column} />
                </div>
              ))}
            </div>
          )}

          {isLoading && <TableSkeleton rows={loadingRows} gridClass={gridClass} columns={columns} />}
          {!isLoading && isEmpty && (
            <EmptyState bare title={emptyTitle} description={emptyDescription} image={emptyImage} action={emptyAction} />
          )}
          {!isLoading && !isEmpty && <div>{children}</div>}
          {!isLoading && !isEmpty && footer}
        </div>
      </Reveal>
    </Phantom>
  );
}
