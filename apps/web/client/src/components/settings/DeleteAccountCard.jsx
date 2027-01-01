import { useState } from "react";
import { AnimatePresence } from "framer-motion";
import { Trash2 } from "lucide-react";

import DeleteAccountDialog from "@/components/settings/DeleteAccountDialog";
import SettingsCard from "@/components/settings/SettingsCard";
import { Button } from "@/components/ui/button";
import { useAuth } from "@/hooks/auth/useAuth";
import { isDemoAccount } from "@/utils/auth/isDemoAccount";

// authPath: this portal's sign-in page, which opens once the account is gone
export default function DeleteAccountCard({ authPath }) {
  const { user } = useAuth();
  const [dialogOpen, setDialogOpen] = useState(false);

  return (
    <SettingsCard
      title="Delete my account"
      description="Delete your login and everything in your workspace for good."
      icon={Trash2}
      isDemoAccount={isDemoAccount(user)}
    >
      <Button type="button" variant="destructive" size="lg" onClick={() => setDialogOpen(true)}>
        Delete my account
      </Button>
      <AnimatePresence>
        {dialogOpen && <DeleteAccountDialog key="dialog" authPath={authPath} onClose={() => setDialogOpen(false)} />}
      </AnimatePresence>
    </SettingsCard>
  );
}
