import { DEMO_ACCOUNT } from "@/constants/auth/demoAccount";
import { isSameEmail } from "@/utils/auth/isSameEmail";

// True for the shared demo account, which nobody can change
export function isDemoAccount(user) {
  return isSameEmail(user?.email ?? "", DEMO_ACCOUNT.email);
}
