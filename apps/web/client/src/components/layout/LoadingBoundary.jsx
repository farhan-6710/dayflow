import { Suspense } from "react";
import { Outlet } from "react-router";

import CenteredLoading from "@/components/shared/CenteredLoading";

// Shows a spinner while a page outside the app shell downloads. Inside it, PageOutlet does this job
export default function LoadingBoundary() {
  return (
    <Suspense fallback={<CenteredLoading />}>
      <Outlet />
    </Suspense>
  );
}
