import { useQuery } from "@tanstack/react-query";

import SelectField from "@/components/shared/SelectField";
import { MYSELF } from "@/constants/projects/projectFor";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { fetchClients } from "@/services/clients/clientsService";

type ProjectForFieldProps = {
  /** A client id, or MYSELF */
  value: string;
  onChange: (value: string) => void;
  disabled: boolean;
};

export default function ProjectForField({ value, onChange, disabled }: ProjectForFieldProps) {
  const { user } = useAuth();
  const userId = user?.id ?? "";

  // Get the clients to choose from
  const clients = useQuery({
    queryKey: QUERY_KEYS.CLIENTS_OF_USER(userId),
    queryFn: () => fetchClients(userId),
  });

  return (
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
  );
}
