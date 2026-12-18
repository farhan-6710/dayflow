import type { ReactNode } from "react";
import { usePresence } from "framer-motion";
import { Loader2 } from "lucide-react";

import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";

type ConfirmationModalProps = {
  title: string;
  description: ReactNode;
  confirmLabel: string;
  confirmVariant?: "default" | "destructive";
  loading: boolean;
  onConfirm: () => void;
  onClose: () => void;
};

// Render it only while it should be open, inside <AnimatePresence> so it can fade out when it closes
export default function ConfirmationModal({
  title,
  description,
  confirmLabel,
  confirmVariant = "destructive",
  loading,
  onConfirm,
  onClose,
}: ConfirmationModalProps) {
  // False once the dialog is closed. It is removed after the fade-out
  const [isOpen, removeDialog] = usePresence();

  return (
    <Dialog open={isOpen} onOpenChange={() => !loading && onClose()}>
      <DialogContent onCloseAutoFocus={() => removeDialog?.()}>
        <DialogHeader>
          <DialogTitle className="text-xl font-normal">{title}</DialogTitle>
          <DialogDescription>{description}</DialogDescription>
        </DialogHeader>
        <DialogFooter>
          <Button variant="outline" size="lg" disabled={loading} onClick={onClose}>
            Cancel
          </Button>
          <Button variant={confirmVariant} size="lg" disabled={loading} onClick={onConfirm}>
            {loading && <Loader2 className="animate-spin" aria-hidden="true" />}
            {confirmLabel}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
