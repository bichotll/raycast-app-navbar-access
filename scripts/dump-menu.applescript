-- Get the frontmost app
tell application "System Events"
	set frontApp to name of first application process whose frontmost is true
	tell process frontApp
		set menuDump to "{"
		set topMenus to menus of menu bar 1
		repeat with topMenu in topMenus
			set menuName to name of topMenu
			set menuDump to menuDump & "\"" & menuName & "\": ["
			set menuItems to menu items of topMenu
			repeat with mItem in menuItems
				try
					set itemName to name of mItem
					if itemName is not "" then
						set menuDump to menuDump & "\"" & itemName & "\", "
					end if
				end try
			end repeat
			if menuDump ends with ", " then set menuDump to text 1 thru -3 of menuDump
			set menuDump to menuDump & "], "
		end repeat
		if menuDump ends with ", " then set menuDump to text 1 thru -3 of menuDump
		set menuDump to menuDump & "}"
	end tell
end tell

-- Print to stdout
return menuDump
