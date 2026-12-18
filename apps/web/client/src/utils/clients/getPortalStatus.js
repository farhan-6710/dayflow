// Off, switched on but the client has not signed in yet, or connected to the client's login
export function getPortalStatus(client) {
  if (!client.portal_enabled) return "off";
  return client.auth_user_id ? "connected" : "waiting";
}
