import type { FormEvent, ReactNode } from "react";
import { usePresence } from "framer-motion";
import { Trash2 } from "lucide-react";

import SubmitButton from "@/components/shared/SubmitButton";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { cn } from "@/lib/utils";

type FormDialogProps = {
  title: string;
  description: string;
  submitLabel: string;
  saving: boolean;
  onClose: () => void;
  onSubmit: (event: FormEvent<HTMLFormElement>) => void;
  /** Set when editing: shows a Delete button, bottom left */
  onDelete?: () => void;
  /** Changes the width, such as "sm:max-w-md" */
  className?: string;
  children: ReactNode;
};

// Render it only while it should be open, inside <AnimatePresence> so it can fade out when it closes
export default function FormDialog({
  title,
  description,
  submitLabel,
  saving,
  onClose,
  onSubmit,
  onDelete,
  className,
  children,
}: FormDialogProps) {
  // False once the dialog is closed. It is removed after the fade-out
  const [isOpen, removeDialog] = usePresence();

  return (
    <Dialog open={isOpen} onOpenChange={onClose}>
      <DialogContent className={cn("max-h-[90svh] overflow-y-auto sm:max-w-lg", className)} onCloseAutoFocus={() => removeDialog?.()}>
        <DialogHeader>
          <DialogTitle className="text-2xl font-normal">{title}</DialogTitle>
          <DialogDescription>{description}</DialogDescription>
        </DialogHeader>
        <form onSubmit={onSubmit} className="space-y-4">
          {children}
          <DialogFooter className={cn(onDelete && "flex-row justify-between sm:justify-between")}>
            {onDelete && (
              <Button type="button" variant="destructive" size="lg" disabled={saving} onClick={onDelete}>
                <Trash2 aria-hidden="true" />
                Delete
              </Button>
            )}
            <div className="flex flex-row flex-wrap justify-end gap-2">
              <Button type="button" variant="outline" size="lg" disabled={saving} onClick={onClose}>
                Cancel
              </Button>
              <SubmitButton loading={saving}>{submitLabel}</SubmitButton>
            </div>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
