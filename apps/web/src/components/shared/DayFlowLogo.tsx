import { BRAND_NAME } from "@/constants/brand/brandManifest";
import { BRAND_LOGO_ICON } from "@/constants/brand/brandAssets";
import { useThemeMode } from "@/hooks/layout/useThemeMode";
import { cn } from "@/lib/utils";

type DayFlowLogoProps = {
  className?: string;
};

export default function DayFlowLogo({ className }: DayFlowLogoProps) {
  const { isDark } = useThemeMode();

  return (
    <img
      src={isDark ? BRAND_LOGO_ICON.dark : BRAND_LOGO_ICON.light}
      alt={BRAND_NAME}
      className={cn("shrink-0 object-contain", className)}
    />
  );
}
