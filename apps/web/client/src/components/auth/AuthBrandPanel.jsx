import { BannerWaves } from "@/components/shared/BackgroundArt";
import DayflowImage from "@/components/shared/DayflowImage";
import DayFlowLogo from "@/components/shared/DayFlowLogo";
import { BRAND_DESCRIPTION, BRAND_NAME, BRAND_TAGLINE, brandManifest } from "@/constants/brand/brandManifest";

// The brand and features beside the sign-in form, on wide screens
export default function AuthBrandPanel({ config }) {
  const { features, subtitle } = brandManifest.portals[config.portal];

  return (
    <aside className="relative isolate hidden flex-col overflow-hidden justify-between gap-8 border-r border-sidebar-border bg-sidebar p-10 text-sidebar-foreground lg:flex xl:p-14">
      <BannerWaves className="bottom-auto h-72 rounded-none" />
      <div className="flex items-center gap-2.5">
        <DayFlowLogo className="size-10" />
        <span className="min-w-0 leading-none">
          <span className="block truncate text-xl">{BRAND_NAME}</span>
          <span className="-mt-1 block truncate text-[11px] text-sidebar-foreground/70">{subtitle}</span>
        </span>
      </div>

      <div className="max-w-lg">
        <DayflowImage
          name={config.illustration}
          className="mb-6 w-full max-w-sm [@media(max-height:760px)]:max-w-56"
        />
        <p className="text-4xl leading-tight text-balance xl:text-5xl">{BRAND_TAGLINE}</p>
        <p className="mt-3 text-sidebar-foreground/70 text-pretty">{BRAND_DESCRIPTION}</p>
      </div>

      <ul className="grid gap-x-8 gap-y-3 text-sm xl:grid-cols-2 [@media(max-height:860px)]:hidden">
        {features.map((feature) => (
          <li key={feature.name}>
            <p>{feature.name}</p>
            <p className="text-xs text-sidebar-foreground/70">{feature.description}</p>
          </li>
        ))}
      </ul>
    </aside>
  );
}
