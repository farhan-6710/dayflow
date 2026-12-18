import type { Project } from "@/types/projects/project";

/** Turns a `projects` row (with its joined client) into the `Project` the app uses. */

const MYSELF_PROJECT_LABEL = "Myself";

export type ProjectRow = Omit<Project, "project_for_label"> & {
  project_for_client?: { company_name: string } | { company_name: string }[] | null;
};

export function bySortOrder(a: Project, b: Project) {
  return a.sort_order - b.sort_order || a.created_at.localeCompare(b.created_at);
}

export function mapProject({ project_for_client: related, ...project }: ProjectRow): Project {
  const client = Array.isArray(related) ? related[0] : related;
  return {
    ...project,
    project_for: project.project_for ?? null,
    sort_order: project.sort_order ?? 0,
    project_for_label: client?.company_name?.trim() || MYSELF_PROJECT_LABEL,
  };
}
