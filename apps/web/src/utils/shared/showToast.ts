import { toast, type ExternalToast } from "sonner";

type ToastType = "success" | "error" | "info";

export function showToast(type: ToastType, message: string, options?: ExternalToast) {
  toast[type](message, options);
}
