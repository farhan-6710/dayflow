import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Plus } from "lucide-react";
import { AnimatePresence } from "framer-motion";

import DeleteReminderDialog from "@/components/reminders/DeleteReminderDialog";
import ReminderFormDialog from "@/components/reminders/ReminderFormDialog";
import RemindersGrid from "@/components/reminders/RemindersGrid";
import EmptyState from "@/components/shared/EmptyState";
import ErrorBanner from "@/components/shared/ErrorBanner";
import PageHeader from "@/components/shared/PageHeader";
import { Button } from "@/components/ui/button";
import { QUERY_KEYS } from "@/constants/shared/queryKeys";
import { useAuth } from "@/hooks/auth/useAuth";
import { fetchReminders } from "@/services/reminders/remindersService";
import type { Reminder } from "@/types/reminders/reminder";

export default function RemindersManagementPage() {
  const { user } = useAuth();
  const userId = user?.id ?? "";

  // The open dialogs, null when closed
  const [editing, setEditing] = useState<Reminder | "new" | null>(null);
  const [deleting, setDeleting] = useState<Reminder | null>(null);

  // Get the reminders
  const reminders = useQuery({
    queryKey: QUERY_KEYS.REMINDERS_OF_USER(userId),
    queryFn: () => fetchReminders(userId),
  });

  // Deleting from the edit dialog closes it and asks first
  const askToDelete = (reminder: Reminder) => {
    setEditing(null);
    setDeleting(reminder);
  };

  // Render the reminders page
  return (
    <>
      <PageHeader
        heading="Daily Reminders"
        description="Repeating nudges by weekday and time. Dated work belongs in the Tasks Calendar."
        actions={
          <Button size="lg" onClick={() => setEditing("new")}>
            <Plus aria-hidden="true" />
            New reminder
          </Button>
        }
      />
      {reminders.isError && (
        <div className="mb-4">
          <ErrorBanner message="Couldn't load your reminders." onRetry={() => void reminders.refetch()} />
        </div>
      )}
      {reminders.data?.length === 0 ? (
        <EmptyState
          image="icon-empty-reminders"
          title="No reminders yet"
          description="Set a reminder for anything you want to repeat, like a weekly client check-in."
          action={
            <Button size="lg" onClick={() => setEditing("new")}>
              <Plus aria-hidden="true" />
              New reminder
            </Button>
          }
        />
      ) : (
        <RemindersGrid
          reminders={reminders.data ?? []}
          isLoading={reminders.isPending}
          onEdit={setEditing}
          onDelete={askToDelete}
        />
      )}
      <AnimatePresence>
        {editing && (
          <ReminderFormDialog
            key={editing === "new" ? "new" : editing.id}
            reminder={editing === "new" ? null : editing}
            onClose={() => setEditing(null)}
            onDelete={askToDelete}
          />
        )}
      </AnimatePresence>
      <AnimatePresence>
        {deleting && <DeleteReminderDialog key={deleting.id} reminder={deleting} onClose={() => setDeleting(null)} />}
      </AnimatePresence>
    </>
  );
}
