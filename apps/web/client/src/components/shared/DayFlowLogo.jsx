import { BRAND_LOGO_ICON } from "@/constants/brand/brandAssets";
import { useThemeMode } from "@/hooks/layout/useThemeMode";
import { cn } from "@/lib/utils";

// The brand name is always written next to it, so it has no alt text
export default function DayFlowLogo({ className }) {
  const { isDark } = useThemeMode();

  return (
    <img
      src={isDark ? BRAND_LOGO_ICON.dark : BRAND_LOGO_ICON.light}
      alt=""
      className={cn("shrink-0 object-contain", className)}
    />
  );
}
