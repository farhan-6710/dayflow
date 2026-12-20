import { m } from "framer-motion";

import DayFlowLogo from "@/components/shared/DayFlowLogo";

/** On the shutters, as on mobile: the logo springs in turning, a line runs across, and an orange ring closes around it like a day. */
export default function TransitionLogoMark({ timing }) {
  return (
    <div className="absolute inset-0 z-50 flex items-center justify-center">
      <m.div
        initial={{ width: 0 }}
        animate={{ width: "100vw", opacity: 0 }}
        transition={{
          width: { delay: timing.lineWidthDelay, duration: timing.lineDuration, ease: "easeInOut" },
          opacity: { delay: timing.lineOpacityDelay, duration: 0.2 },
        }}
        className="absolute h-0.5 bg-foreground"
      />

      <m.div
        initial={{ scale: 0, opacity: 0, rotate: -25 }}
        animate={{ scale: 1, opacity: 1, rotate: 0 }}
        transition={{
          scale: { duration: timing.logoEnterDuration, ease: "backOut" },
          opacity: { duration: 0.4 },
          rotate: { duration: timing.logoEnterDuration, ease: "backOut" },
        }}
        className="relative z-10"
      >
        <m.div
          animate={{ scale: 0, opacity: 0 }}
          transition={{ delay: timing.logoExitDelay, duration: timing.logoExitDuration }}
          className="relative flex size-60 items-center justify-center rounded-full border-2 border-foreground bg-background shadow-[0_0_60px_color-mix(in_oklab,var(--foreground)_21%,transparent)] dark:shadow-[0_0_60px_color-mix(in_oklab,var(--foreground)_16%,transparent)]"
        >
          {/* The ring: a disc in the brand gradient, uncovered clockwise, with a smaller disc on top */}
          <m.span
            initial={{ "--closed": "0%" }}
            animate={{ "--closed": "100%" }}
            transition={{ delay: timing.ringDelay, duration: timing.ringDuration, ease: "easeInOut" }}
            className="absolute inset-2.5 rounded-full bg-brand-gradient mask-[conic-gradient(#000_var(--closed),transparent_0)]"
          >
            <span className="absolute inset-0.75 rounded-full bg-background" />
          </m.span>
          <DayFlowLogo className="relative size-32" />
        </m.div>
      </m.div>
    </div>
  );
}
