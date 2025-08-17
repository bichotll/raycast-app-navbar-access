import { MenuItemTreeNode } from "../../types";

export const filterEmptyMenuItemTreeNodes = (menuItemTreeNodes: MenuItemTreeNode[]): MenuItemTreeNode[] => {
  return menuItemTreeNodes.filter((node) => {
    return !!node.name && node?.name.trim() !== "" && (!node.parent || node.parent.name.trim() !== "");
  });
}