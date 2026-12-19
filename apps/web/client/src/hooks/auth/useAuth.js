import { useContext } from "react";

import { AuthContext } from "@/providers/authContext";

// The signed-in user, their profile and the loading state, from AuthProvider
export function useAuth() {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error("useAuth must be used within AuthProvider");
  }
  return context;
}
