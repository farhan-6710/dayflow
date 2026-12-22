import { useQuery } from "@tanstack/react-query";
import { Filter } from "lucide-react";

import OptionDropdown from "@/components/shared/OptionDropdown";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { fetchClients } from "@/services/clients/clientsService";

// A dropdown above the calendar that shows only what is for one client. value: a client id, or "" for all
export default function CalendarClientFilter({ value, onChange }) {
  // Fetch the clients to choose from using the clients API
  const clients = useQuery({
    queryKey: QUERY_KEYS.CLIENTS,
    queryFn: fetchClients,
  });

  return (
    <OptionDropdown
      label="Filter by client"
      value={value}
      onChange={onChange}
      options={[
        { value: "", label: "All clients" },
        ...(clients.data ?? []).map((client) => ({ value: client.id, label: client.company_name })),
      ]}
      icon={Filter}
      className="w-auto max-w-56"
      disabled={clients.isError}
    />
  );
}
