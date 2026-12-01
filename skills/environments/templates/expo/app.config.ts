// app.config.ts: per-environment app identity for Expo.
// Static settings stay in app.json; this file overrides what differs per variant.
// APP_VARIANT is set by eas.json build profiles and the local "dev" script.
import type { ConfigContext, ExpoConfig } from "expo/config";

const BASE_ID = "com.example.app"; // TODO: your reverse-DNS base (prod ID)
const BASE_NAME = "Example"; // TODO: your app name

type Variant = "development" | "preview" | "production";

const VARIANTS: Record<Variant, { idSuffix: string; nameSuffix: string; env: string }> = {
  development: { idSuffix: ".dev", nameSuffix: " Dev", env: "dev" },
  preview: { idSuffix: ".staging", nameSuffix: " Staging", env: "staging" },
  production: { idSuffix: "", nameSuffix: "", env: "prod" },
};

function resolveVariant(raw: string | undefined): Variant {
  const value = raw ?? "production";
  if (value in VARIANTS) {
    return value as Variant;
  }
  // Fail loudly: a typo must never silently build against production.
  throw new Error(`Unknown APP_VARIANT "${value}". Use development, preview or production.`);
}

export default ({ config }: ConfigContext): ExpoConfig => {
  const variant = resolveVariant(process.env.APP_VARIANT);
  const { idSuffix, nameSuffix, env } = VARIANTS[variant];
  const appId = `${BASE_ID}${idSuffix}`;

  return {
    ...config,
    name: `${BASE_NAME}${nameSuffix}`,
    slug: config.slug ?? "example", // TODO: keep the slug from app.json
    ios: {
      ...config.ios,
      bundleIdentifier: appId,
      // Firebase only: per-environment config files (public identifiers).
      // googleServicesFile: `./config/${env}/GoogleService-Info.plist`,
    },
    android: {
      ...config.android,
      package: appId,
      // googleServicesFile: `./config/${env}/google-services.json`,
    },
    extra: {
      ...config.extra,
      appEnv: env, // read at runtime with expo-constants; non-secret only
    },
  };
};
