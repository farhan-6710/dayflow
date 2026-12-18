// A full page with one message and what to do next: the call ended, or it can't be opened
export default function MeetingMessage({ title, description, children }) {
  return (
    <main className="mx-auto flex min-h-svh max-w-md flex-col items-center justify-center gap-3 px-4 text-center">
      <h1 className="text-3xl text-balance">{title}</h1>
      {description && <p className="text-muted-foreground text-pretty">{description}</p>}
      <div className="mt-3 flex flex-wrap justify-center gap-2">{children}</div>
    </main>
  );
}
