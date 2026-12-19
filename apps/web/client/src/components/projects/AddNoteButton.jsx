import { Plus } from "lucide-react";
import { Link } from "react-router";

import { Button } from "@/components/ui/button";
import { buildProjectNotePath } from "@/constants/routes/workspaceRoutes";

// Opens the note editor on an empty note
export default function AddNoteButton({ projectId }) {
  return (
    <Button asChild variant="brand" className="h-10">
      <Link to={buildProjectNotePath(projectId, "new")}>
        <Plus aria-hidden="true" />
        Add Note
      </Link>
    </Button>
  );
}
