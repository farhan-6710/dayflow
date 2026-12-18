import { domAnimation, LazyMotion, MotionConfig } from "framer-motion";
import { QueryClientProvider } from "@tanstack/react-query";
import { RouterProvider } from "react-router";

import { router } from "@/app/router";
import { useTauriOAuthDeepLink } from "@/hooks/auth/useTauriOAuthDeepLink";
import { queryClient } from "@/lib/queryClient";
import AuthProvider from "@/providers/AuthProvider";
import ThemeProvider from "@/providers/ThemeProvider";
import { Toaster } from "@/components/ui/sonner";

export default function App() {
  // Finishes a Google sign-in that comes back to the desktop app
  useTauriOAuthDeepLink();

  return (
    <MotionConfig reducedMotion="user">
      <LazyMotion features={domAnimation} strict>
        <QueryClientProvider client={queryClient}>
          <AuthProvider>
            <ThemeProvider>
              <RouterProvider router={router} />
              <Toaster position="top-center" />
            </ThemeProvider>
          </AuthProvider>
        </QueryClientProvider>
      </LazyMotion>
    </MotionConfig>
  );
}
