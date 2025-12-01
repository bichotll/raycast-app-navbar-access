import { ActionPanel, Action, List, closeMainWindow } from "@raycast/api";
import { useEffect, useState } from "react";
import { getNavbarMenu } from "./lib/getNavbarMenu";
import { MenuItemTreeNode } from "./types";
import { flattenMenuItemsIterative } from "./lib/flattenMenuItemsIterative";
import { filterEmptyMenuItemTreeNodes } from "./lib/filterEmptyMenuItemTreeNodes";
import { executeMenuItem } from "./lib/executeMenuItem";
import { fuzzySearchMenuItems } from "./lib/fuzzySearchMenuItems";

export default function Command() {
  const [searchText, setSearchText] = useState("");

  const [isLoadingMenu, setIsLoadingMenu] = useState(true);
  const [menuItemTreeNodes, setMenuItemTreeNode] = useState<MenuItemTreeNode[] | undefined>();
  const [filteredMenuItemTreeNodes, setFilteredMenuItemTreeNode] = useState<MenuItemTreeNode[] | undefined>();

  useEffect(function loadAndProcessNavbarMenu() {
    (async () => {
      const menuItems = await getNavbarMenu();
      const menuItemTreeNodes = filterEmptyMenuItemTreeNodes(
        flattenMenuItemsIterative(menuItems)
      );

      setMenuItemTreeNode(menuItemTreeNodes);
      setFilteredMenuItemTreeNode(menuItemTreeNodes);
      setIsLoadingMenu(false);
    })();
  }, [])

  useEffect(function filterMenuItemsBySearchText() {
    if (!menuItemTreeNodes) {
      return;
    }

    const filteredMenuItemTreeNodes = fuzzySearchMenuItems(menuItemTreeNodes, searchText);
    setFilteredMenuItemTreeNode(filteredMenuItemTreeNodes);
  }, [searchText, menuItemTreeNodes]);

  return (
    <List
      isLoading={isLoadingMenu}
      onSearchTextChange={setSearchText}
      searchBarPlaceholder="Search menu item..."
      throttle
    >
      <List.Section title="Results" subtitle={filteredMenuItemTreeNodes?.length + ""}>
        {filteredMenuItemTreeNodes?.map((filteredMenuItemTreeNode) =>
          <SearchListItem key={filteredMenuItemTreeNode.fullPathName} menuItemTreeNode={filteredMenuItemTreeNode} />
        )}
      </List.Section>
    </List>
  );
}

function SearchListItem({ menuItemTreeNode: menuItemTreeNode }: { menuItemTreeNode: MenuItemTreeNode }) {
  const handleExecuteMenuItem = async () => {
    const menuPath = menuItemTreeNode.fullPathName.split(" > ");
    await closeMainWindow();
    executeMenuItem(menuPath);
  };

  return (
    <List.Item
      title={menuItemTreeNode.fullPathName}
      actions={
        <ActionPanel>
          <ActionPanel.Section>
            <Action title="Execute" onAction={handleExecuteMenuItem} />
          </ActionPanel.Section>
        </ActionPanel>
      }
    />
  );
}
