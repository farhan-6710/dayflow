/** A project shared with the signed-in client. Always active. */
export type PortalProject = {
  id: string;
  name: string;
  color_hex: string;
  /** The freelancer who shared it */
  provider_name: string;
};
