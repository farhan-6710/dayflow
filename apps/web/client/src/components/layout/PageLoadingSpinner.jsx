import { Suspense } from "react";
import { Outlet } from "react-router";

import CenteredLoading from "@/components/shared/CenteredLoading";

// Shows a spinner while a page outside the page frame downloads. Inside it, PageContent does this job
export default function PageLoadingSpinner() {
  return (
    <Suspense fallback={<CenteredLoading />}>
      <Outlet />
    </Suspense>
  );
}
