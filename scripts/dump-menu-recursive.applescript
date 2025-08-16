-- This AppleScript reads and lists the GUI menu items of the currently active application.
-- IMPORTANT: For this script to work, you must enable "UI Scripting"
-- in macOS System Settings (or System Preferences) under
-- "Privacy & Security" -> "Accessibility".
-- You will need to grant permission to the application running this script (e.g., Script Editor).

on run
    set menuItemsList to {}
    set appIsRunning to false

    -- Get the name of the frontmost application
    tell application "System Events"
        set targetAppName to name of first process whose frontmost is true
    end tell

    -- Check if the application is running (it should be, as it's the frontmost)
    tell application "System Events"
        set runningApps to name of every process
        if targetAppName is in runningApps then
            set appIsRunning to true
        end if
    end tell

    -- In this case, the app should always be running if it's frontmost,
    -- but we keep the structure for robustness.
    if not appIsRunning then
        -- This block is unlikely to be hit if targetAppName is correctly set to the frontmost app
        display dialog "The current application '" & targetAppName & "' is not running. This is unexpected. Attempting to activate it." buttons {"OK"} default button "OK"
        try
            tell application targetAppName
                activate -- Activate the application
                delay 1 -- Give the app some time to load its UI
            end tell
        on error errMsg
            display dialog "Could not activate '" & targetAppName & "'. Error: " & errMsg buttons {"OK"} default button "OK" with icon caution
            return
        end try
    else
        -- If the app is already running, bring it to the front to ensure its menu bar is active
        tell application targetAppName
            activate
        end tell
        delay 0.5 -- Give it a moment to become active
    end if

    -- Now, interact with the application's UI
    tell application "System Events"
        -- Ensure the process for the target app exists
        if not (exists process targetAppName) then
            display dialog "Could not find process for '" & targetAppName & "' after attempting to activate. Exiting." buttons {"OK"} default button "OK" with icon caution
            return
        end if

        tell process targetAppName
            -- Check if the menu bar exists
            if not (exists menu bar 1) then
                display dialog "No menu bar found for '" & targetAppName & "'. This might indicate a problem with UI scripting permissions or the application's structure." buttons {"OK"} default button "OK" with icon caution
                return
            end if

            -- Get all menu bar items
            set menuBarItems to menu bar items of menu bar 1

            -- Iterate through each menu bar item, starting from the second one (index 2)
            repeat with i from 2 to count of menuBarItems -- Changed from 'from 1' to 'from 2'
                set currentMenuBarItem to item i of menuBarItems
                set menuBarItemName to name of currentMenuBarItem
                log "Processing menu bar item: " & menuBarItemName
                copy menuBarItemName to end of menuItemsList

                -- Get the menu attached to the menu bar item
                if exists menu 1 of currentMenuBarItem then
                    set currentMenu to menu 1 of currentMenuBarItem

                    -- Get all menu items within this menu
                    set topLevelMenuItems to menu items of currentMenu

                    -- Iterate through each top-level menu item
                    repeat with j from 1 to count of topLevelMenuItems
                        set currentTopLevelMenuItem to item j of topLevelMenuItems
                        set topLevelMenuItemName to name of currentTopLevelMenuItem
                        log "  Top-level menu item: " & topLevelMenuItemName
                        copy "  " & topLevelMenuItemName to end of menuItemsList

                        -- Check for sub-menus (e.g., "File" -> "Open Recent" -> "item")
                        if exists menu 1 of currentTopLevelMenuItem then
                            set subMenu to menu 1 of currentTopLevelMenuItem
                            set subMenuItems to menu items of subMenu

                            -- Iterate through sub-menu items
                            repeat with k from 1 to count of subMenuItems
                                set currentSubMenuItem to item k of subMenuItems
                                set subMenuItemName to name of currentSubMenuItem
                                log "    Sub-menu item: " & subMenuItemName
                                copy "    " & subMenuItemName to end of menuItemsList
                            end repeat
                        end if
                    end repeat
                end if
            end repeat
        end tell
    end tell

    -- The collected menu items are now stored in the 'menuItemsList' variable.
    -- You can add custom logic here to process or display them as needed.

end run
