import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import ProjectForField from "@/components/projects/ProjectForField";
import ColorPicker from "@/components/shared/ColorPicker";
import FormDialog from "@/components/shared/FormDialog";
import TextField from "@/components/shared/TextField";
import { MYSELF } from "@/constants/projects/projectFor";
import { DEFAULT_PROJECT_COLOR } from "@/constants/shared/avatarColors";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useCloseFormDialog } from "@/hooks/unsaved-changes/useCloseFormDialog";
import { createProject, updateProject } from "@/services/projects/projectsService";
import { showToast } from "@/utils/shared/showToast";

// project: null adds a new project
// fixedClientId: adds the new project for this client, without a choice
export default function ProjectFormDialog({ project, fixedClientId, onClose, onDelete }) {
  const queryClient = useQueryClient();

  // The form starts from the saved project, or the defaults for a new one
  const savedForm = {
    name: project?.name ?? "",
    color: project?.color_hex ?? DEFAULT_PROJECT_COLOR,
    projectFor: project?.project_for ?? fixedClientId ?? MYSELF,
  };
  const [form, setForm] = useState(savedForm);

  // Check the form. Update the project, or create a new one, then refresh the projects and close the dialog
  const saveMutation = useMutation({
    mutationFn: () => {
      if (!form.name.trim()) {
        throw new Error("Give the project a name.");
      }

      const projectToSave = {
        name: form.name.trim(),
        color_hex: form.color,
        project_for: form.projectFor === MYSELF ? null : form.projectFor,
      };
      return project ? updateProject(project.id, projectToSave) : createProject(projectToSave);
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: QUERY_KEYS.PROJECTS });
      showToast("success", project ? "Project updated." : "Project created.");
      onClose();
    },
    onError: (error) => showToast("error", error.message),
  });

  const close = useCloseFormDialog({
    id: "project-form-dialog",
    hasUnsavedChanges: JSON.stringify(form) !== JSON.stringify(savedForm),
    isCreate: !project,
    onSave: saveMutation.mutateAsync,
    onClose,
  });

  const onSubmit = (event) => {
    event.preventDefault();
    saveMutation.mutate();
  };

  return (
    <FormDialog
      title={project ? "Edit project" : "New project"}
      description="A folder for notes and links, personal or for a client."
      submitLabel={project ? "Save changes" : "Create project"}
      saving={saveMutation.isPending}
      onClose={close}
      onSubmit={onSubmit}
      onDelete={project && onDelete ? () => onDelete(project) : undefined}
    >
      <TextField
        id="project-name"
        label="Project name"
        placeholder="e.g. Website redesign"
        value={form.name}
        onChange={(name) => setForm({ ...form, name })}
        disabled={saveMutation.isPending}
        required
      />
      <ProjectForField
        value={form.projectFor}
        onChange={(projectFor) => setForm({ ...form, projectFor })}
        disabled={saveMutation.isPending || Boolean(fixedClientId)}
      />
      <ColorPicker value={form.color} onChange={(color) => setForm({ ...form, color })} />
    </FormDialog>
  );
}
