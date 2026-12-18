import AccentText from "@/components/site/section/AccentText";

/** `text` with the `accent` part (an exact substring) set in AccentText; plain text when there is no accent. */
export default function AccentTitle({ text, accent }: { text: string; accent?: string }) {
  const start = accent ? text.indexOf(accent) : -1;
  if (!accent || start < 0) return <>{text}</>;

  return (
    <>
      {text.slice(0, start)}
      <AccentText>{accent}</AccentText>
      {text.slice(start + accent.length)}
    </>
  );
}
