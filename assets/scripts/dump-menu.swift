// A Swift command-line tool to list the menu items of the currently active application.
//
// To compile and run this code:
// 1. Save it as a file named `dump-menu.swift`.
// 2. Open Terminal.
// 3. Compile the file with the following command:
//    swiftc -o dump-menu dump-menu.swift -framework Cocoa -framework Accessibility
// 4. Run the compiled executable:
//    ./dump-menu
//
// IMPORTANT: This tool will require Accessibility permissions. The first time you run it,
// macOS will prompt you to grant permission. Go to System Settings > Privacy & Security
// > Accessibility and enable the permission for your compiled executable.

import Cocoa
import Accessibility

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

// Function to recursively list menu items
func listMenuItems(menuElement: AXUIElement, indentation: Int) {
    var menuItemsRef: AnyObject?
    let status = AXUIElementCopyAttributeValue(menuElement, kAXChildrenAttribute as CFString, &menuItemsRef)
    
    // Replaced 'guard' statement with an 'if let' statement
    if status == .success, let menuItems = menuItemsRef as? [AXUIElement] {
    
        // Create an indentation string for readability
        let indent = String(repeating: " ", count: indentation)
        
        for item in menuItems {
            var nameRef: AnyObject?
            AXUIElementCopyAttributeValue(item, kAXTitleAttribute as CFString, &nameRef)
            
            // Use a default name if one isn't available
            let itemName = (nameRef as? String) ?? "(Untitled)"
            
            // We will skip the first menu item (typically the application name)
            if indentation == 0 && itemName == "Apple" { // The Apple menu
                continue
            }
            
            print("\(indent)\(itemName)")
            
            // Check for sub-menus and recursively list them
            var subMenuRef: AnyObject?
            AXUIElementCopyAttributeValue(item, kAXChildrenAttribute as CFString, &subMenuRef)
            
            if let subMenu = subMenuRef as? [AXUIElement] {
                // Safely unwrap the first element before passing it to the recursive call
                if let firstSubMenuItem = subMenu.first {
                    listMenuItems(menuElement: firstSubMenuItem, indentation: indentation + 2)
                }
            }
        }
    }
}

// Main execution block
print("Fetching menus for the frontmost application...")
if let menuBar = getFrontmostApplicationUIElement() {
    print("Found menu bar. Listing menu items:")
    listMenuItems(menuElement: menuBar, indentation: 0) // Fixed missing argument label
} else {
    print("Failed to get menu bar.")
}
