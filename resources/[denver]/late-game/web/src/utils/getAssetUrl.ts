import { isEnvBrowser } from "./misc";

export const getAssetUrl = (path: string) => {
  if (!isEnvBrowser()) {
    return `nui://${(window as any).GetParentResourceName()}/${path}`;
  }

  console.log("teste");
  return `./${path}`;
};
