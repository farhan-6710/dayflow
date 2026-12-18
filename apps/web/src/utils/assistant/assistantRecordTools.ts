import { buildClientPath, buildProjectNotePath, buildProjectPath } from "@/constants/routes/workspaceRoutes";
import {
  MAX_RESULTS,
  matchesQuery,
  textArg,
  type AssistantTool,
} from "@/utils/assistant/assistantToolHelpers";
import { fetchClients } from "@/services/clients/clientsService";
import { fetchNotes } from "@/services/notes/notesService";
import { fetchProjects } from "@/services/projects/projectsService";

const SNIPPET_LENGTH = 160;

export const findProjects: AssistantTool = async (userId, args) => {
  const query = textArg(args, "query");
  const projects = (await fetchProjects(userId)).filter(
    (project) => (!args.active_only || project.is_active) && matchesQuery(`${project.name} ${project.project_for_label}`, query),
  );
  return {
    projects: projects.slice(0, MAX_RESULTS).map((project) => ({
      name: project.name,
      client: project.project_for_label,
      active: project.is_active,
      link: buildProjectPath(project.id),
    })),
    total: projects.length,
  };
};

export const findClients: AssistantTool = async (userId, args) => {
  const query = textArg(args, "query");
  const clients = (await fetchClients(userId)).filter((client) =>
    matchesQuery(`${client.company_name} ${client.client_name ?? ""}`, query),
  );
  return {
    clients: clients.slice(0, MAX_RESULTS).map((client) => ({
      company: client.company_name,
      contact: client.client_name,
      email: client.email,
      active: client.is_active,
      link: buildClientPath(client.id),
    })),
    total: clients.length,
  };
};

export const searchNotes: AssistantTool = async (userId, args) => {
  const query = textArg(args, "query");
  const [notes, projects] = await Promise.all([fetchNotes(userId), fetchProjects(userId)]);
  const projectNames = new Map(projects.map((project) => [project.id, project.name]));
  const found = notes
    .filter((note) => matchesQuery(`${note.title} ${note.body ?? ""}`, query))
    .sort((a, b) => b.updated_at.localeCompare(a.updated_at));
  return {
    notes: found.slice(0, MAX_RESULTS).map((note) => ({
      title: note.title,
      snippet: (note.body ?? "").slice(0, SNIPPET_LENGTH),
      project: note.project_id ? projectNames.get(note.project_id) : null,
      link: note.project_id ? buildProjectNotePath(note.project_id, note.id) : null,
    })),
    total: found.length,
  };
};
