import ClientChip from "@/components/clients/ClientChip";

/** Overlapping circles with the first letter of a few clients, as on the projects page. */
export default function ClientAvatars({ clients }) {
  return (
    <div aria-hidden="true" className="flex">
      {clients.map((client) => (
        <ClientChip
          key={client.id}
          client={client}
          className="border-3 border-card not-first:-ml-3 max-sm:nth-4:hidden sm:size-14 sm:text-xl sm:not-first:-ml-4"
        />
      ))}
    </div>
  );
}
