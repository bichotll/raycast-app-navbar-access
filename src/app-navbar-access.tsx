import { ActionPanel, Action, List } from "@raycast/api";
import { useEffect, useState } from "react";
import { getNavbarMenu } from "./lib/getNavbarMenu";
import { MenuItemTreeNode } from "./types";
import { flattenMenuItemsIterative } from "./lib/flattenMenuItemsIterative";
import { filterEmptyMenuItemTreeNodes } from "./lib/filterEmptyMenuItemTreeNodes";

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
    if (searchText.trim() === "") {
      setFilteredMenuItemTreeNode(menuItemTreeNodes);
      return;
    }

    const lowerCaseSearchText = searchText.toLowerCase();
    const filteredMenuItemTreeNodes = menuItemTreeNodes?.filter((menuItemTreeNode) =>
      menuItemTreeNode.fullPathName.toLowerCase().includes(lowerCaseSearchText)
    );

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
  return (
    <List.Item
      title={menuItemTreeNode.fullPathName}
      subtitle={menuItemTreeNode.shortcut ? `Shortcut: ${menuItemTreeNode.shortcut}` : ""}
      actions={
        <ActionPanel>
          <ActionPanel.Section>
            <Action.CopyToClipboard title="fdsafdsa Copy Name" content={menuItemTreeNode.name} />
          </ActionPanel.Section>
        </ActionPanel>
      }
    />
  );
}
