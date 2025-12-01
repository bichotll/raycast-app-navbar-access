import Fuse from "fuse.js";
import { MenuItemTreeNode } from "../../types";

export function fuzzySearchMenuItems(menuItems: MenuItemTreeNode[], searchText: string): MenuItemTreeNode[] {
  if (!searchText.trim()) {
    return menuItems;
  }

  const fuse = new Fuse(menuItems, {
    keys: [
      { name: "fullPathName", weight: 1 },
      { name: "name", weight: 1.5 }, // Prioritize matches in the item name itself
    ],
    threshold: 0.3, // 0 = exact match, 1 = match anything. 0.4 is a good balance
    ignoreLocation: true, // Don't penalize matches far in the string
    useExtendedSearch: false, // Can be enabled for advanced queries
  });

  return fuse.search(searchText).map((result) => result.item);
}
