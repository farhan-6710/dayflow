import { CardArt, PanelWaves } from "@/components/shared/Art";
import DirectoryTableColumnLabel from "@/components/shared/DirectoryTableColumnLabel";
import EmptyState from "@/components/shared/EmptyState";
import Phantom from "@/components/shared/Phantom";
import Reveal from "@/components/shared/Reveal";
import TableSkeleton from "@/components/shared/TableSkeleton";
import { panelClassName } from "@/constants/shared/layoutStyles";
import { LIST_LOADING_ROWS } from "@/hooks/shared/usePagination";
import { cn } from "@/lib/utils";

/** List screen: grid table from `md` up. Below that the column header hides and rows stack as cards. */
// art: the drawing behind the top, see CardArt. Left out when filters fill that corner
// gridClass: `md:grid-cols-[...]` class, shared by the header and the rows.
// action: sits opposite the title, for the list's main action.
// headerAside: search and filters, on their own row under the title.
// footer: pagination, under the rows.
export default function DirectoryTable({
  art,
  title,
  gridClass,
  columns,
  isLoading = false,
  loadingRows = LIST_LOADING_ROWS,
  isEmpty = false,
  emptyTitle,
  emptyDescription,
  emptyImage,
  emptyAction,
  action,
  headerAside,
  footer,
  children,
}) {
  return (
    <Phantom loading={isLoading}>
      <Reveal as="section" className={cn(panelClassName, "grid min-w-0 gap-4 overflow-hidden p-4 sm:p-5")}>
        {art && <CardArt name={art} besideButton={Boolean(action)} />}
        <PanelWaves />
        {(title || action) && (
          <div className="flex items-center justify-between gap-3">
            <div className="min-w-0">
              {title}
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
