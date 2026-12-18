import { useState } from "react";

import ActivityChatThread from "@/components/client-activities/ActivityChatThread";
import EmptyState from "@/components/shared/EmptyState";
import SelectField from "@/components/shared/SelectField";

// The Chat tab. Every project has its own chat between the freelancer and the client
// projectId: on a project page
// projects: elsewhere, the projects to choose from
export default function ActivityChat({ projectId, projects = [], canEdit, raisedBy }) {
  const [chosenId, setChosenId] = useState(null);
  const openId = projectId ?? chosenId ?? projects[0]?.id;

  // If there is no project, there is nobody to chat with yet
  if (!openId) {
    return (
      <EmptyState
        bare
        className="mt-3 py-6"
        image="icon-empty-projects"
        title="No projects yet"
        description="Every project has its own chat. It opens here once there is one."
      />
    );
  }

  // The key starts the chat again when another project is chosen
  return (
    <div className="mt-5 grid min-w-0 gap-4">
      {!projectId && projects.length > 1 && (
        <SelectField
          label="Project"
          value={openId}
          onChange={setChosenId}
          options={projects.map((project) => ({ value: project.id, label: project.name }))}
        />
      )}
      <ActivityChatThread key={openId} projectId={openId} canEdit={canEdit} raisedBy={raisedBy} />
    </div>
  );
}
