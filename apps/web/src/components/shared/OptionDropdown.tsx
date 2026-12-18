import { ChevronDown, type LucideIcon } from "lucide-react";

import { cn } from "@/lib/utils";
import { Button } from "@/components/ui/button";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuRadioGroup,
  DropdownMenuRadioItem,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";

type OptionDropdownOption<T extends string> = {
  value: T;
  label: string;
};

type OptionDropdownProps<T extends string> = {
  value: T;
  onChange: (value: T) => void;
  options: OptionDropdownOption<T>[];
  label: string;
  placeholder?: string;
  disabled?: boolean;
  className?: string;
  menuClassName?: string;
  icon?: LucideIcon;
};

export default function OptionDropdown<T extends string>({
  value,
  onChange,
  options,
  label,
  placeholder = "Select option",
  disabled = false,
  className,
  menuClassName,
  icon: Icon,
}: OptionDropdownProps<T>) {
  const selected = options.find((option) => option.value === value);

  return (
    <DropdownMenu modal={false}>
      <DropdownMenuTrigger asChild>
        <Button
          variant="outline"
          disabled={disabled}
          aria-label={`${label}: ${selected?.label ?? placeholder}`}
          className={cn("h-10 w-full min-w-0 justify-between font-normal", className)}
        >
          {Icon && <Icon className="text-muted-foreground" aria-hidden="true" />}
          <span className="flex-1 truncate text-left">{selected?.label ?? placeholder}</span>
          <ChevronDown className="text-muted-foreground" aria-hidden="true" />
        </Button>
      </DropdownMenuTrigger>
      <DropdownMenuContent align="start" className={cn("max-h-72 w-(--radix-dropdown-menu-trigger-width) overflow-y-auto", menuClassName)}>
        {/* Radix reports a plain string; it is always one of `options`. */}
        <DropdownMenuRadioGroup value={value} onValueChange={(next) => onChange(next as T)}>
          {options.map((option) => (
            <DropdownMenuRadioItem key={option.value} value={option.value}>
              {option.label}
            </DropdownMenuRadioItem>
          ))}
        </DropdownMenuRadioGroup>
      </DropdownMenuContent>
    </DropdownMenu>
  );
}
