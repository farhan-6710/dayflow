import { dayflowImageSrc } from "@/constants/shared/dayflowImages";
import { useThemeMode } from "@/hooks/layout/useThemeMode";
import { cn } from "@/lib/utils";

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
