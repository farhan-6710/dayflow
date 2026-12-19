// The address of a 3D picture, in its light or dark version
export function dayflowImageSrc(name, isDark) {
  const folder = name.startsWith("icon-") ? "icons" : "illustrations";
  return `/images/dayflow/${folder}/${name}-${isDark ? "dark" : "light"}.webp`;
}
