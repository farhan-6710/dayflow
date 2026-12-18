export type DirectoryTableColumn = {
  label: string;
  align?: "left" | "center" | "right";
  className?: string;
  /** Makes the header a sort button. */
  onSort?: () => void;
  sortDirection?: "asc" | "desc" | null;
};
