import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { AnimatePresence } from "framer-motion";

import ConfirmationModal from "@/components/shared/ConfirmationModal";
import { Switch } from "@/components/ui/switch";
import { PORTAL_STATUS_LABELS } from "@/constants/clients/directory";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { givePortalAccess, removePortalAccess } from "@/services/clients/portalAccessService";
import type { Client } from "@/types/clients/client";
import { getPortalStatus } from "@/utils/clients/getPortalStatus";
import { showToast } from "@/utils/shared/showToast";

// The only place that gives a client access to the portal
export default function PortalAccessSwitch({ client }: { client: Client }) {
  const queryClient = useQueryClient();
  const [confirmOpen, setConfirmOpen] = useState(false);

  // Give or remove access, then refresh the client and close the question
  const accessMutation = useMutation({
    mutationFn: (isOn: boolean) =>
      isOn ? givePortalAccess(client.id, client.email ?? "") : removePortalAccess(client.id),
    onSuccess: (_result, isOn) => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.CLIENTS });
      showToast("success", isOn ? "Portal access given." : "Portal access removed.");
      setConfirmOpen(false);
    },
    onError: () => {
      void queryClient.invalidateQueries({ queryKey: QUERY_KEYS.CLIENTS });
      showToast("error", "Couldn't change portal access. Check the client's email and try again.");
    },
  });

  // Turning it on asks first. Turning it off can always be undone
  const onCheckedChange = (isOn: boolean) => {
    if (isOn) {
      setConfirmOpen(true);
    } else {
      accessMutation.mutate(false);
    }
  };

  return (
    <div className="flex items-center gap-3">
      <Switch
        aria-label="Portal access"
        className="relative after:absolute after:-inset-3"
        checked={client.portal_enabled}
        disabled={!client.email || accessMutation.isPending}
        onCheckedChange={onCheckedChange}
      />
      <span>{client.email ? PORTAL_STATUS_LABELS[getPortalStatus(client)] : "Add an email first"}</span>
      <AnimatePresence>
        {confirmOpen && (
          <ConfirmationModal
            key="dialog"
            title="Give portal access?"
            description={
              <>
                Give <strong className="break-all text-foreground">{client.email}</strong> access to this client's
                projects? Check the address: whoever owns it can sign in and see them.
              </>
            }
            confirmLabel="Give access"
            confirmVariant="default"
            loading={accessMutation.isPending}
            onConfirm={() => accessMutation.mutate(true)}
            onClose={() => setConfirmOpen(false)}
          />
        )}
      </AnimatePresence>
    </div>
  );
}
