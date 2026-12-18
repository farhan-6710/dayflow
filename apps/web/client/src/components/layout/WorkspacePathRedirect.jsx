import { Navigate, useLocation } from "react-router";

import { WORKSPACE_PREFIX } from "@/constants/routes/workspaceRoutes";

/** Unknown paths without a portal prefix (for example `/dashboard`) go to the same path under `/workspace`. */
export default function WorkspacePathRedirect() {
  const { pathname, search, hash } = useLocation();
  return <Navigate to={`${WORKSPACE_PREFIX}${pathname}${search}${hash}`} replace />;
}
