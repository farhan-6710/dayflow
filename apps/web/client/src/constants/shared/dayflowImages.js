export function dayflowImageSrc(name, isDark) {
  const folder = name.startsWith("icon-") ? "icons" : "illustrations";
  return `/images/dayflow/${folder}/${name}-${isDark ? "dark" : "light"}.webp`;
}
