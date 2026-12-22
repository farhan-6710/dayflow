import { avatarStyle } from "@/constants/shared/avatarColors";

/** Overlapping circles with the first letter and colour of a few projects, as on mobile. */
export default function ProjectAvatars({ projects }) {
  return (
    <div aria-hidden="true" className="flex">
      {projects.map((project) => (
        <span
          key={project.id}
          style={avatarStyle(project.color_hex)}
          className="flex size-9 items-center justify-center rounded-full border-3 border-card select-none not-first:-ml-3 sm:not-first:-ml-4 max-sm:nth-4:hidden sm:size-14 sm:text-xl"
        >
          {project.name.charAt(0).toUpperCase()}
        </span>
      ))}
    </div>
  );
}
