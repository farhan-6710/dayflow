import { useThemeMode } from "@/hooks/layout/useThemeMode";
import { cn } from "@/lib/utils";

// The address of a 3D picture, in its light or dark version
function dayflowImageSrc(name, isDark) {
  const folder = name.startsWith("icon-") ? "icons" : "illustrations";
  return `/images/dayflow/${folder}/${name}-${isDark ? "dark" : "light"}.webp`;
}

/** Custom 3D art: picks the file matching the active theme. Decorative, so it has no alt text. */
export default function DayflowImage({ name, className }) {
  const { isDark } = useThemeMode();

  return (
    <img
      src={dayflowImageSrc(name, isDark)}
      alt=""
      loading="lazy"
      decoding="async"
      draggable={false}
      className={cn("object-contain select-none", className)}
    />
  );
}
