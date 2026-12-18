// Every character is its own span, keyed by its place in the text, so typing only animates the new ones.
// The characters of a word sit in one span that cannot break, so lines still wrap between words.
export default function AssistantWords({ text }: { text: string }) {
  // Each part is a word or the spaces after it, with the place where it starts
  const parts = [...text.matchAll(/\s+|\S+/g)].map((match) => ({ part: match[0], start: match.index }));

  return parts.map(({ part, start }) =>
    part.trim() === "" ? (
      part
    ) : (
      <span key={start} className="inline-block whitespace-nowrap">
        {Array.from(part, (character, index) => (
          <span key={index} className="inline-block animate-stream-char">
            {character}
          </span>
        ))}
      </span>
    ),
  );
}
