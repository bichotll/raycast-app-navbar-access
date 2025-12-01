export type MenuItem = {
  name: string;
  shortcut?: string;
  children?: MenuItem[];
};

export type MenuItemTreeNode = {
  name: string;
  shortcut?: string;
  fullPathName: string;
  parent?: MenuItemTreeNode;
};
