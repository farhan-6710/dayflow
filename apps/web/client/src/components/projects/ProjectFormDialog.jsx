import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";

import ProjectColorPicker from "@/components/projects/ProjectColorPicker";
import ProjectForField from "@/components/projects/ProjectForField";
import FormDialog from "@/components/shared/FormDialog";
import TextField from "@/components/shared/TextField";
import { DEFAULT_PROJECT_COLOR } from "@/constants/projects/projectColors";
import { MYSELF } from "@/constants/projects/projectFor";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useUnsavedDialog } from "@/hooks/unsaved-changes/useUnsavedDialog";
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

  // Update the project, or create a new one, then refresh the projects and close the dialog
  const saveMutation = useMutation({
    mutationFn: () => {
      const input = {
        name: form.name.trim(),
        color_hex: form.color,
        project_for: form.projectFor === MYSELF ? null : form.projectFor,
      };
      return project ? updateProject(project.id, input) : createProject(input);
    },
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.PROJECTS });
      showToast("success", project ? "Project updated." : "Project created.");
      onClose();
    },
    onError: () => showToast("error", "Couldn't save the project. Please try again."),
  });

  // Check the form, then save. Throws on failure, so the unsaved changes question stays open
  const save = async () => {
    if (!form.name.trim()) {
      showToast("error", "Give the project a name.");
      throw new Error("The project name is required.");
    }
    await saveMutation.mutateAsync();
  };

  const close = useUnsavedDialog({
    id: "project-form-dialog",
    isDirty: JSON.stringify(form) !== JSON.stringify(savedForm),
    isCreate: !project,
    onSave: save,
    onClose,
  });

  // The user has already seen the error as a toast
  const onSubmit = (event) => {
    event.preventDefault();
    save().catch(() => undefined);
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
      <ProjectColorPicker value={form.color} onChange={(color) => setForm({ ...form, color })} />
    </FormDialog>
  );
}
