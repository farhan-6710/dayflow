import TextField from "@/components/shared/TextField";
import { Switch } from "@/components/ui/switch";
import type { ClientForm } from "@/types/clients/client";

type ClientFormFieldsProps = {
  form: ClientForm;
  onChange: (form: ClientForm) => void;
  disabled: boolean;
  /** A new client is always active, so the switch is left out */
  isNew: boolean;
  /** The email changed and the client has portal access */
  losesAccess: boolean;
};

export default function ClientFormFields({ form, onChange, disabled, isNew, losesAccess }: ClientFormFieldsProps) {
  return (
    <>
      <div className="grid gap-4 sm:grid-cols-2">
        <TextField
          id="client-company"
          label="Company or brand"
          value={form.companyName}
          onChange={(companyName) => onChange({ ...form, companyName })}
          disabled={disabled}
          required
        />
        <TextField
          id="client-name"
          label="Contact name"
          value={form.clientName}
          onChange={(clientName) => onChange({ ...form, clientName })}
          disabled={disabled}
        />
        <TextField
          id="client-email"
          label="Email"
          type="email"
          value={form.email}
          hint={losesAccess ? "Portal access turns off until you give it again." : undefined}
          onChange={(email) => onChange({ ...form, email })}
          disabled={disabled}
        />
        <TextField
          id="client-mobile"
          label="Mobile"
          type="tel"
          value={form.mobileNumber}
          onChange={(mobileNumber) => onChange({ ...form, mobileNumber })}
          disabled={disabled}
        />
        <TextField
          id="client-secondary-name"
          label="Secondary contact"
          value={form.secondaryContactName}
          onChange={(secondaryContactName) => onChange({ ...form, secondaryContactName })}
          disabled={disabled}
        />
        <TextField
          id="client-secondary-number"
          label="Secondary number"
          type="tel"
          value={form.secondaryContactNumber}
          onChange={(secondaryContactNumber) => onChange({ ...form, secondaryContactNumber })}
          disabled={disabled}
        />
      </div>
      <TextField
        id="client-website"
        label="Website"
        inputMode="url"
        placeholder="https://"
        value={form.websiteUrl}
        onChange={(websiteUrl) => onChange({ ...form, websiteUrl })}
        disabled={disabled}
      />
      {!isNew && (
        <div className="flex min-h-10 items-center justify-between gap-4">
          <label htmlFor="client-active" className="text-sm">
            Active client
          </label>
          <Switch
            id="client-active"
            className="relative after:absolute after:-inset-3"
            checked={form.isActive}
            disabled={disabled}
            onCheckedChange={(isActive) => onChange({ ...form, isActive })}
          />
        </div>
      )}
    </>
  );
}
