import { Globe, Info, KeyRound, Mail, Phone, User, UserPlus } from "lucide-react";

import PortalAccessSwitch from "@/components/clients/PortalAccessSwitch";
import DetailsPanel from "@/components/shared/DetailsPanel";
import { safeExternalHref } from "@/utils/shared/safeExternalHref";

const LINK_CLASS = "underline-offset-4 hover:underline";

// The client's contact details
export default function ClientSummary({ client }) {
  const websiteHref = client.website_url ? safeExternalHref(client.website_url) : undefined;
  const secondary = [client.secondary_contact_name, client.secondary_contact_number].filter(Boolean).join(" · ");
  const rows = [
    { icon: User, label: "Contact", value: client.client_name },
    {
      icon: Mail,
      label: "Email",
      value: client.email ? (
        <a href={`mailto:${client.email}`} className={LINK_CLASS}>
          {client.email}
        </a>
      ) : null,
    },
    {
      icon: Phone,
      label: "Mobile",
      value: client.mobile_number ? (
        <a href={`tel:${client.mobile_number}`} className={LINK_CLASS}>
          {client.mobile_number}
        </a>
      ) : null,
    },
    { icon: UserPlus, label: "Secondary", value: secondary },
    {
      icon: Globe,
      label: "Website",
      value:
        client.website_url && websiteHref ? (
          <a href={websiteHref} target="_blank" rel="noopener noreferrer" className={LINK_CLASS}>
            {client.website_url}
          </a>
        ) : (
          client.website_url
        ),
    },
    { icon: KeyRound, label: "Portal Access", value: <PortalAccessSwitch client={client} /> },
  ];

  return (
    <DetailsPanel
      icon={Info}
      art="people"
      title="Client Details"
      rows={rows.map((row) => ({ ...row, value: row.value || <span className="text-muted-foreground">Not added</span> }))}
    />
  );
}
