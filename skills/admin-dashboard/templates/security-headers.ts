// Security headers for the admin console. Use from next.config.ts:
//
//   import type { NextConfig } from "next";
//   import { securityHeaders } from "./security-headers";
//   const nextConfig: NextConfig = {
//     async headers() {
//       return [{ source: "/:path*", headers: securityHeaders }];
//     },
//   };
//   export default nextConfig;
//
// Replace BACKEND_ORIGINS with the exact origins your auth and API calls use
// (find them in the browser's network tab and CSP violation messages).

const BACKEND_ORIGINS = [
  // "https://<project>.supabase.co",
  // "https://identitytoolkit.googleapis.com",
  // "https://securetoken.googleapis.com",
].join(" ");

const csp = [
  "default-src 'self'",
  "script-src 'self'", // see the Next.js nonce-based CSP guide if inline scripts are needed
  "style-src 'self' 'unsafe-inline'",
  "img-src 'self' data: blob:",
  "font-src 'self'",
  `connect-src 'self' ${BACKEND_ORIGINS}`.trim(),
  "frame-ancestors 'none'",
  "base-uri 'self'",
  "form-action 'self'",
  "object-src 'none'",
].join("; ");

export const securityHeaders = [
  { key: "Content-Security-Policy", value: csp },
  { key: "Strict-Transport-Security", value: "max-age=63072000; includeSubDomains" },
  { key: "X-Frame-Options", value: "DENY" },
  { key: "X-Content-Type-Options", value: "nosniff" },
  { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
  { key: "Permissions-Policy", value: "camera=(), microphone=(), geolocation=()" },
  { key: "X-Robots-Tag", value: "noindex, nofollow" },
];
