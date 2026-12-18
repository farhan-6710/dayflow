import { useMutation } from "@tanstack/react-query";
import { useNavigate } from "react-router";

import ConfirmationModal from "@/components/shared/ConfirmationModal";
import { useAuth } from "@/hooks/auth/useAuth";
import { showToast } from "@/utils/shared/showToast";

type LogOutDialogProps = {
  /** The sign-in page to go to */
  redirectTo: string;
  onClose: () => void;
};

export default function LogOutDialog({ redirectTo, onClose }: LogOutDialogProps) {
  const { signOut } = useAuth();
  const navigate = useNavigate();

  // Sign out and go back to the sign-in page
  const signOutMutation = useMutation({
    mutationFn: signOut,
    onSuccess: () => navigate(redirectTo, { replace: true }),
    onError: () => showToast("error", "Couldn't log you out. Check your connection and try again."),
  });

  return (
    <ConfirmationModal
      title="Log out?"
      description="You'll need to sign in again to get back to your account."
      confirmLabel="Log Out"
      confirmVariant="default"
      loading={signOutMutation.isPending}
      onConfirm={() => signOutMutation.mutate()}
      onClose={onClose}
    />
  );
}
