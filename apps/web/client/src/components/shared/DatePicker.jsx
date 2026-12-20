import { useState } from "react";
import { format } from "date-fns";
import { CalendarIcon, X } from "lucide-react";

import { formFieldGroupClassName, formLabelClassName } from "@/constants/shared/formStyles";
import { cn } from "@/lib/utils";
import { Button } from "@/components/ui/button";
import { Calendar } from "@/components/ui/calendar";
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover";
import { parseDateValue, serializeDateValue } from "@/utils/shared/dateValue";

// value: `yyyy-MM-dd`, or empty when nothing is selected. minDate: the first day that can be chosen.
export default function DatePicker({
  id,
  label,
  value,
  onChange,
  disabled = false,
  placeholder = "Select date",
  minDate,
  onClear,
}) {
  const [open, setOpen] = useState(false);
  const selected = parseDateValue(value);

  const picker = (
    <Popover open={open} onOpenChange={setOpen}>
      <PopoverTrigger asChild>
        <Button
          id={id}
          variant="outline"
          disabled={disabled}
          className="h-10 w-full justify-start font-normal"
        >
          <CalendarIcon className="text-muted-foreground" aria-hidden="true" />
          <span className={cn(!selected && "text-muted-foreground")}>
            {selected ? format(selected, "MMMM do, yyyy") : placeholder}
          </span>
        </Button>
      </PopoverTrigger>
      <PopoverContent className="w-auto p-0" align="start">
        <Calendar
          mode="single"
          selected={selected}
          defaultMonth={selected}
          disabled={minDate && { before: minDate }}
          onSelect={(date) => {
            if (date) {
              onChange(serializeDateValue(date));
              setOpen(false);
            }
          }}
        />
      </PopoverContent>
    </Popover>
  );

  if (!label) {
    return picker;
  }

  return (
    <div className={formFieldGroupClassName}>
      <div className="flex min-h-6 items-center justify-between gap-2">
        <label htmlFor={id} className={formLabelClassName}>
          {label}
        </label>
        {onClear && value && (
          <Button variant="ghost" size="xs" disabled={disabled} onClick={onClear}>
            <X aria-hidden="true" />
            Clear
          </Button>
        )}
      </div>
      {picker}
    </div>
  );
}
