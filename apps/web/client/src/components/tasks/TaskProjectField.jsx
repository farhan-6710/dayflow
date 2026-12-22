import { useQuery } from "@tanstack/react-query";

import ErrorBanner from "@/components/shared/ErrorBanner";
import SelectField from "@/components/shared/SelectField";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { fetchProjects } from "@/services/projects/projectsService";

// The project a task is for, which also gives its client. value: a project id, or "" for a personal task
export default function TaskProjectField({ value, onChange, disabled }) {
  // Fetch the projects to choose from using the projects API
  const projects = useQuery({
    queryKey: QUERY_KEYS.PROJECTS,
    queryFn: fetchProjects,
  });

  return (
    <>
      <SelectField
        label="Project"
        value={value}
        onChange={onChange}
        options={[
          { value: "", label: "Personal (no project)" },
          // Inactive projects take no new work, but a task keeps its own
          ...(projects.data ?? [])
            .filter((project) => project.is_active || project.id === value)
            .map((project) => ({ value: project.id, label: `${project.name} · ${project.project_for_label}` })),
        ]}
        placeholder={projects.isPending ? "Loading projects…" : "Select a project"}
        disabled={disabled}
      />
      {projects.isError && <ErrorBanner message="Couldn't load your projects." onRetry={() => projects.refetch()} />}
    </>
  );
}
