import RouteTransitionWindow from "@/components/layout/RouteTransitionWindow";
import { useRouteTransition } from "@/hooks/layout/useRouteTransition";

/** Shutter transition between shell routes. Must sit inside `UnsavedChangesProvider`. */
export default function RouteTransition() {
  const isNavigating = useRouteTransition();
  return <RouteTransitionWindow isNavigating={isNavigating} />;
}
