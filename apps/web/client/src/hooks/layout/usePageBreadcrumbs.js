import { createContext, useContext, useEffect } from "react";

export const BreadcrumbTrailContext = createContext({ trail: [], setTrail: () => undefined });

/** Adds a detail page's own steps after its section in the header breadcrumbs. */
export function usePageBreadcrumbs(items) {
  const { setTrail } = useContext(BreadcrumbTrailContext);
  const key = JSON.stringify(items);

  useEffect(() => {
    setTrail(JSON.parse(key));
    return () => setTrail([]);
  }, [key, setTrail]);
}
