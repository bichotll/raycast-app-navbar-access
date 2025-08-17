import { showToast, Toast } from "@raycast/api";
import { exec } from "node:child_process";
import path from "node:path";
import { MenuItem } from "../../types";

export async function getNavbarMenu() {
    return new Promise<MenuItem[]>((resolve, reject) => {
      exec(path.resolve(__dirname, "./assets/scripts/dump-menu-json"), (error, stdout, stderr) => {
        if (error) {
          showToast({ style: Toast.Style.Failure, title: "Failed to get menu structure", message: String(error) });
          reject(error);
          return;
        }
        resolve(JSON.parse(stdout));
      });
    });
}