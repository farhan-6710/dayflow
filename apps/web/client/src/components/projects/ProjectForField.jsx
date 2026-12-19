import { useQuery } from "@tanstack/react-query";

import ErrorBanner from "@/components/shared/ErrorBanner";
import SelectField from "@/components/shared/SelectField";
import { MYSELF } from "@/constants/projects/projectFor";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { fetchClients } from "@/services/clients/clientsService";

// value: a client id, or MYSELF
export default function ProjectForField({ value, onChange, disabled }) {
  // Fetch the clients to choose from using the clients API
  const clients = useQuery({
    queryKey: QUERY_KEYS.CLIENTS,
    queryFn: fetchClients,
  });

  return (
    <>
      <SelectField
        label="Project for"
        value={value}
        onChange={onChange}
        options={[
          { value: MYSELF, label: "Myself" },
          ...(clients.data ?? []).map((client) => ({ value: client.id, label: client.company_name })),
        ]}
        placeholder={clients.isPending ? "Loading clients…" : "Select a client"}
        disabled={disabled}
      />
      {clients.isError && <ErrorBanner message="Couldn't load your clients." onRetry={() => clients.refetch()} />}
    </>
  );
}
