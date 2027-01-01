import ProcessStepPreview from "@/components/site/previews/ProcessStepPreview";
import BlurIn from "@/components/site/motion/BlurIn";
import PageSection from "@/components/site/section/PageSection";
import SectionIntro from "@/components/site/section/SectionIntro";
import { FLOATING_ICONS } from "@/constants/site/floatingIcons";
import { PROCESS, PROCESS_STEPS } from "@/constants/site/homeContent";

/** Working process: four steps in cards on a row, each opening on a preview scene of that step. */
export default function ProcessSection() {
  return (
    <PageSection tone="paper" icons={FLOATING_ICONS.process} defer>
      <SectionIntro eyebrow={PROCESS.pill} title={PROCESS.title} accent={PROCESS.accent} count={PROCESS_STEPS.length} center />
      <ol className="mt-10 mb-0 grid list-none gap-4 p-0 sm:grid-cols-2 lg:grid-cols-4">
        {PROCESS_STEPS.map((step, index) => {
          const Icon = step.icon;
          return (
            <BlurIn
              as="li"
              key={step.num}
              delay={0.1 + index * 0.08}
              className="group relative h-full rounded-lg border border-border bg-card p-4 transition-all duration-300 hover:-translate-y-0.5 hover:border-chart-1/50"
            >
              <ProcessStepPreview index={index} />
              <div className="mt-5 flex items-center gap-2.5">
                <span className="flex size-8 flex-none items-center justify-center rounded-full bg-chart-1/15 text-chart-1 transition-colors group-hover:bg-primary group-hover:text-primary-foreground">
                  <Icon className="size-4" aria-hidden="true" />
                </span>
                <h3 className="m-0 font-heading text-lg text-foreground">{step.title}</h3>
                <span className="ml-auto font-heading text-xl text-chart-1/50 tabular-nums">{step.num}</span>
              </div>
              <p className="mt-2 mb-0 text-sm leading-relaxed text-muted-foreground">{step.text}</p>
            </BlurIn>
          );
        })}
      </ol>
    </PageSection>
  );
}
