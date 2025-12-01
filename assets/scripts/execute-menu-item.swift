// A Swift command-line tool to execute a menu item in the currently active application.
//
// To compile and run this code:
// 1. Save it as a file named `execute-menu-item.swift`.
// 2. Open Terminal.
// 3. Compile the file with the following command:
//    swiftc -o execute-menu-item execute-menu-item.swift -framework Cocoa -framework Accessibility
// 4. Run the compiled executable with a menu item path:
//    ./execute-menu-item "File" "Open"
//    ./execute-menu-item "Edit" "Copy"
//
// IMPORTANT: This tool will require Accessibility permissions. The first time you run it,
// macOS will prompt you to grant permission. Go to System Settings > Privacy & Security
// > Accessibility and enable the permission for your compiled executable.

import Cocoa
import Accessibility
import Carbon.HIToolbox

// Function to get the frontmost application's AXUIElement
func getFrontmostApplicationUIElement() -> AXUIElement? {
    if let frontmostApp = NSWorkspace.shared.frontmostApplication {
        let processID = frontmostApp.processIdentifier
        let appRef = AXUIElementCreateApplication(processID)
        
        var result: CFTypeRef?
        let status = AXUIElementCopyAttributeValue(appRef, kAXMenuBarAttribute as CFString, &result)
        
        if status == .success {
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

// Function to find a menu item by name path and execute it
// menuPath: array of menu item names, e.g., ["File", "Open"]
func executeMenuItem(menuElement: AXUIElement, menuPath: [String]) -> Bool {
    guard !menuPath.isEmpty else {
        print("Error: Menu path cannot be empty.")
        return false
    }
    
    let targetName = menuPath[0]
    let remainingPath = Array(menuPath.dropFirst())
    
    var menuItemsRef: AnyObject?
    let status = AXUIElementCopyAttributeValue(menuElement, kAXChildrenAttribute as CFString, &menuItemsRef)
    
    guard status == .success, let menuItems = menuItemsRef as? [AXUIElement] else {
        print("Error: Could not retrieve menu items.")
        return false
    }
    
    // Search for the menu item with matching name
    for item in menuItems {
        var nameRef: AnyObject?
        AXUIElementCopyAttributeValue(item, kAXTitleAttribute as CFString, &nameRef)
        
        let itemName = (nameRef as? String) ?? ""
        
        if itemName == targetName {
            // If this is the last item in the path, execute it
            if remainingPath.isEmpty {
                let pressStatus = AXUIElementPerformAction(item, kAXPressAction as CFString)
                if pressStatus == .success {
                    print("✓ Successfully executed menu item: \(itemName)")
                    return true
                } else {
                    print("Error: Could not execute menu item '\(itemName)'.")
                    return false
                }
            } else {
                // Need to traverse deeper into submenu
                var childrenRef: AnyObject?
                let childStatus = AXUIElementCopyAttributeValue(item, kAXChildrenAttribute as CFString, &childrenRef)
                
                if childStatus == .success, let children = childrenRef as? [AXUIElement], let firstChild = children.first {
                    // Recursively search in the submenu
                    return executeMenuItem(menuElement: firstChild, menuPath: remainingPath)
                } else {
                    print("Error: Menu item '\(itemName)' does not have a submenu.")
                    return false
                }
            }
        }
    }
    
    print("Error: Menu item '\(targetName)' not found.")
    return false
}

// Main execution block
if CommandLine.arguments.count < 2 {
    print("Usage: execute-menu-item <menu-path-items...>")
    print("Example: execute-menu-item File Open")
    print("Example: execute-menu-item Edit \"Copy Special\"")
    exit(1)
}

// Get menu path from command line arguments (skip first argument which is the program name)
let menuPath = Array(CommandLine.arguments.dropFirst())

if let menuBar = getFrontmostApplicationUIElement() {
    let success = executeMenuItem(menuElement: menuBar, menuPath: menuPath)
    exit(success ? 0 : 1)
} else {
    print("Failed to get menu bar.")
    exit(1)
}
