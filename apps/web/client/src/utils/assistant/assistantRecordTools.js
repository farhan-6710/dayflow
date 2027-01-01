import { buildClientPath, buildProjectNotePath, buildProjectPath } from "@/constants/routes/workspaceRoutes";
import {
  MAX_RESULTS,
  matchesQuery,
  textArg,
} from "@/utils/assistant/assistantToolAnswers";
import { fetchClients } from "@/services/clients/clientsService";
import { searchNotes as findNotes } from "@/services/notes/notesService";
import { fetchProjects } from "@/services/projects/projectsService";

export const findProjects = async (args) => {
  const query = textArg(args, "query");
  const projects = (await fetchProjects()).filter(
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

export const findClients = async (args) => {
  const query = textArg(args, "query");
  const clients = (await fetchClients()).filter((client) =>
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

export const searchNotes = async (args) => {
  const { notes, total_notes } = await findNotes(textArg(args, "query"));
  return {
    notes: notes.map((note) => ({
      title: note.title,
      snippet: note.snippet ?? "",
      project: note.project_name,
      link: note.project_id ? buildProjectNotePath(note.project_id, note.id) : null,
    })),
    total: total_notes,
  };
};
