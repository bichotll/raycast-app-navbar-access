export type MenuItem = {
  name: string;
  children?: MenuItem[];
};

export type MenuItemTreeNode = {
  name: string;
  fullPathName: string;
  parent?: MenuItemTreeNode;
};
