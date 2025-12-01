import { MenuItem, MenuItemTreeNode } from "../../types";

export function flattenMenuItemsIterative(menuItems: MenuItem[]): MenuItemTreeNode[] {
  const result: MenuItemTreeNode[] = [];
  const stack: { item: MenuItem; parent?: MenuItemTreeNode }[] = [];

  for (const item of menuItems) {
    stack.push({ item, parent: undefined });
  }

  while (stack.length > 0) {
    const { item, parent } = stack.pop()!;

    const fullPathName = parent ? `${parent.fullPathName} > ${item.name}` : item.name;

    const treeNode: MenuItemTreeNode = {
      name: item.name,
      shortcut: item.shortcut,
      fullPathName,
      parent: parent,
    };
    result.push(treeNode);

    if (item.children) {
      // Add children in reverse order to the stack to maintain the correct
      // processing order (left-to-right, top-to-bottom).
      for (let i = item.children.length - 1; i >= 0; i--) {
        stack.push({ item: item.children[i], parent: treeNode });
      }
    }
  }

  return result;
}