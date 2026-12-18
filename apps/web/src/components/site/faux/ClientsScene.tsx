import Arrive from "@/components/site/faux/Arrive";
import FauxAvatar from "@/components/site/faux/FauxAvatar";
import FauxBar from "@/components/site/faux/FauxBar";
import FauxPill from "@/components/site/faux/FauxPill";

export default function ClientsScene({ step }: { step: number }) {
  return (
    <div className="grid w-full gap-1">
      <Arrive show={step >= 1}>
        <div className="flex items-center gap-2 rounded-md bg-card px-2 py-1.5 shadow-xs">
          <FauxAvatar initials="PC" tone="green" className="size-6 text-[10px]" />
          <span className="truncate text-[13px] text-foreground">Pine &amp; Co.</span>
          <FauxPill tone="accent" className="ml-auto">New</FauxPill>
        </div>
      </Arrive>
      {["62%", "48%"].map((width) => (
        <div key={width} className="flex items-center gap-2 px-2 py-1.5">
          <span className="size-6 flex-none rounded-full bg-muted-foreground/15" />
          <FauxBar width={width} />
        </div>
      ))}
    </div>
  );
}
