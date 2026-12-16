/// <reference types="vite/client" />

interface ImportMetaEnv {
  readonly VITE_PAI_LAUNCH_TOKEN?: string;
}

interface ImportMeta {
  readonly env: ImportMetaEnv;
}
