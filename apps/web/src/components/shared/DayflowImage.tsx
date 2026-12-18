import { dayflowImageSrc, type DayflowImageName } from "@/constants/shared/dayflowImages";
import { useThemeMode } from "@/hooks/layout/useThemeMode";
import { cn } from "@/lib/utils";

type DayflowImageProps = {
  name: DayflowImageName;
  alt?: string;
  className?: string;
};

/** Custom 3D art: picks the file matching the active theme. Decorative unless `alt` is given. */
export default function DayflowImage({ name, alt = "", className }: DayflowImageProps) {
  const { isDark } = useThemeMode();

  return (
    <img
      src={dayflowImageSrc(name, isDark)}
      alt={alt}
      loading="lazy"
      decoding="async"
      draggable={false}
      className={cn("object-contain select-none", className)}
    />
  );
}
