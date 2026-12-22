import { useQuery } from "@tanstack/react-query";

import ErrorBanner from "@/components/shared/ErrorBanner";
import SelectField from "@/components/shared/SelectField";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { fetchClients } from "@/services/clients/clientsService";

// The client a task is for. value: a client id, or "" for no client
export default function TaskClientField({ value, onChange, disabled }) {
  // Fetch the clients to choose from using the clients API
  const clients = useQuery({
    queryKey: QUERY_KEYS.CLIENTS,
    queryFn: fetchClients,
  });

  return (
    <>
      <SelectField
        label="Client"
        value={value}
        onChange={onChange}
        options={[
          { value: "", label: "No client" },
          // Inactive clients take no new work, but a task keeps its own
          ...(clients.data ?? [])
            .filter((client) => client.is_active || client.id === value)
            .map((client) => ({ value: client.id, label: client.company_name })),
        ]}
        placeholder={clients.isPending ? "Loading clients…" : "Select a client"}
        disabled={disabled}
      />
      {clients.isError && <ErrorBanner message="Couldn't load your clients." onRetry={() => clients.refetch()} />}
    </>
  );
}
