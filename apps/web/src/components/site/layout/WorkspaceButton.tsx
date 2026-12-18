import { LayoutDashboard } from "lucide-react";
import { Link } from "react-router";

import { Button } from "@/components/ui/button";
import { WORKSPACE_DASHBOARD_PATH } from "@/constants/routes/workspaceRoutes";

type WorkspaceButtonProps = { className?: string; onClick?: () => void };

/** Header call to action. The workspace is guarded, so signed-out visitors land on its sign-in page. */
export default function WorkspaceButton({ className, onClick }: WorkspaceButtonProps) {
  return (
    <Button asChild size="lg" className={className}>
      <Link to={WORKSPACE_DASHBOARD_PATH} onClick={onClick}>
        <LayoutDashboard aria-hidden="true" />
        Open Workspace
      </Link>
    </Button>
  );
}
