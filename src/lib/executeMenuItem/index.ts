import { showToast, Toast } from "@raycast/api";
import { exec } from "node:child_process";
import path from "node:path";

export async function executeMenuItem(menuPath: string[]) {
  return new Promise<void>((resolve, reject) => {
    const args = menuPath.map(item => `"${item}"`).join(" ");
    const command = `${path.resolve(__dirname, "./assets/scripts/execute-menu-item")} ${args}`;
    
    exec(command, (error, stdout, stderr) => {
      if (error) {
        showToast({ style: Toast.Style.Failure, title: "Failed to execute menu item", message: String(error) });
        reject(error);
        return;
      }
      showToast({ style: Toast.Style.Success, title: "Menu item executed", message: stdout.trim() });
      resolve();
    });
  });
}
