/** Morning 5–12, afternoon 12–17, evening 17–5 (wraps midnight). startHour is included, endHour is not. */
const GREETING_RANGES = [
  { label: "Good Morning", startHour: 5, endHour: 12 },
  { label: "Good Afternoon", startHour: 12, endHour: 17 },
  { label: "Good Evening", startHour: 17, endHour: 5 },
];

function hourInRange(hour, startHour, endHour) {
  return startHour < endHour ? hour >= startHour && hour < endHour : hour >= startHour || hour < endHour;
}

// "Good Morning", "Good Afternoon" or "Good Evening", by the hour
function getGreeting(now = new Date()) {
  const hour = now.getHours();
  const range = GREETING_RANGES.find((item) => hourInRange(hour, item.startHour, item.endHour));
  return range?.label ?? "Good Evening";
}

/** "Hi" up to 640px wide, where a longer greeting crowds the name; the time of day above that. */
export default function ResponsiveGreeting({ name }) {
  return (
    <>
      <span className="min-[641px]:hidden">Hi</span>
      <span className="hidden min-[641px]:inline">{getGreeting()}</span>, {name}
    </>
  );
}
