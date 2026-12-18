import { ACTIVITY_SKELETON_CELLS } from "@/constants/client-activities/activityOptions";
import TableSkeleton from "@/components/shared/TableSkeleton";

/** The activities panel on a screen whose project or client hasn't loaded yet. */
export default function ClientActivitiesSkeleton({ title }: { title: string }) {
  return <TableSkeleton rows={3} panel title={title} cells={ACTIVITY_SKELETON_CELLS} />;
}
