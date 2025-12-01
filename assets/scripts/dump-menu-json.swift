// A Swift command-line tool to list the menu items of the currently active application.
//
// To compile and run this code:
// 1. Save it as a file named `dump-menu.swift`.
// 2. Open Terminal.
// 3. Compile the file with the following command:
//    swiftc -o dump-menu-json dump-menu.swift -framework Cocoa -framework Accessibility
// 4. Run the compiled executable:
//    ./dump-menu-json
//
// IMPORTANT: This tool will require Accessibility permissions. The first time you run it,
// macOS will prompt you to grant permission. Go to System Settings > Privacy & Security
// > Accessibility and enable the permission for your compiled executable.

import Cocoa
import Accessibility
import Carbon.HIToolbox // <-- Added this import to resolve the error

// Define a Codable struct to represent a menu item in our data model.
// `Codable` allows us to easily convert this struct to and from JSON.
struct MenuItem: Codable {
    let name: String
    let shortcut: String?
    let shortcutModifier: String?
    var children: [MenuItem]? // An optional array of children, for sub-menus
}

// Function to get the frontmost application's AXUIElement
func getFrontmostApplicationUIElement() -> AXUIElement? {
    // Get the frontmost application
    if let frontmostApp = NSWorkspace.shared.frontmostApplication {
        let processID = frontmostApp.processIdentifier
        let appRef = AXUIElementCreateApplication(processID)
        
        // Check if we have a valid UI element
        var result: CFTypeRef?
        let status = AXUIElementCopyAttributeValue(appRef, kAXMenuBarAttribute as CFString, &result)
        
        // Check for success before attempting to cast the result.
        if status == .success {
            // Now that we know the status is successful, we can safely cast the result.
            // Using `as!` here is safe because we already checked for `status == .success`.
            let menuBar = result as! AXUIElement
            return menuBar
        } else {
            print("Error: Could not get menu bar for the frontmost application (\(frontmostApp.localizedName ?? "Unknown")).")
            print("Please ensure this tool has been granted Accessibility permissions in System Settings.")
            return nil
        }
    } else {
        print("Error: Could not determine the frontmost application.")
        return nil
    }
}

// Function to recursively build an array of menu item structs.
// This function no longer prints, it returns a structured result.
func getMenuItems(menuElement: AXUIElement) -> [MenuItem] {
    var menuItemsArray: [MenuItem] = []
    
    var menuItemsRef: AnyObject?
    let status = AXUIElementCopyAttributeValue(menuElement, kAXChildrenAttribute as CFString, &menuItemsRef)
    
    // Check for success and safely cast the result.
    if status == .success, let menuItems = menuItemsRef as? [AXUIElement] {
        for item in menuItems {
            var nameRef: AnyObject?
            AXUIElementCopyAttributeValue(item, kAXTitleAttribute as CFString, &nameRef)
            
            let itemName = (nameRef as? String) ?? "(Untitled)"
            
            // We will skip the first menu item (typically the application name)
            if itemName == "Apple" { // The Apple menu
                continue
            }

            var shortcutModifierRef: CFTypeRef?
            var shortcutModifier = ""

            if AXUIElementCopyAttributeValue(item, kAXMenuItemCmdModifiersAttribute as CFString, &shortcutModifierRef) == .success {
                if let modifiers = shortcutModifierRef as? Int {
                    // Map the modifier flags to their string representation.
                    if (modifiers & kAXShiftModifierFlag) != 0 { shortcutModifier += "⇧" }
                    if (modifiers & kAXControlModifierFlag) != 0 { shortcutModifier += "⌃" }
                    if (modifiers & kAXAlternateModifierFlag) != 0 { shortcutModifier += "⌥" }
                    if (modifiers & kAXCommandModifierFlag) != 0 { shortcutModifier += "⌘" }
                    
                    print("Shortcut Modifiers: \(shortcutModifier)")
                }
            }

            var shortcutRef: CFTypeRef?
            AXUIElementCopyAttributeValue(item, kAXMenuItemCmdCharAttribute as CFString, &shortcutRef)

            let shortcut: String? = (shortcutRef as? String) ?? nil
            
            // Check for sub-menus and recursively get their children
            var subMenuRef: AnyObject?
            AXUIElementCopyAttributeValue(item, kAXChildrenAttribute as CFString, &subMenuRef)
            
            var children: [MenuItem]?
            if let subMenu = subMenuRef as? [AXUIElement] {
                // Safely unwrap the first element before passing it to the recursive call
                if let firstSubMenuItem = subMenu.first {
                    // Recursive call to get children
                    children = getMenuItems(menuElement: firstSubMenuItem)
                }
            }
            
            // Append the new MenuItem to our array
            let menuItem = MenuItem(name: itemName, shortcut: shortcut, shortcutModifier: shortcutModifier, children: children)
            menuItemsArray.append(menuItem)
        }
    }
    
    return menuItemsArray
}

// Main execution block
if let menuBar = getFrontmostApplicationUIElement() {
    // Get the menu items as a structured array
    let menuItems = getMenuItems(menuElement: menuBar)
    
    // Create a JSON encoder
    let encoder = JSONEncoder()
    encoder.outputFormatting = .prettyPrinted // For readable JSON
    
    do {
        // Encode the structured data into JSON
        let jsonData = try encoder.encode(menuItems)
        
        // Convert the JSON Data to a String and print it
        if let jsonString = String(data: jsonData, encoding: .utf8) {
            print(jsonString)
        }
    } catch {
        print("Error encoding JSON: \(error.localizedDescription)")
    }
    
} else {
    print("Failed to get menu bar.")
}
