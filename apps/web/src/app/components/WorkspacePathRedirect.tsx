import { Navigate, useLocation } from "react-router";

import { WORKSPACE_PREFIX } from "@/app/constants/workspaceRoutes";

/** Unknown paths without a portal prefix (for example `/dashboard`) go to the same path under `/workspace`. */
export function WorkspacePathRedirect() {
  const { pathname, search, hash } = useLocation();
  return <Navigate to={`${WORKSPACE_PREFIX}${pathname}${search}${hash}`} replace />;
}
