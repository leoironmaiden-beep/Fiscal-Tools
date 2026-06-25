import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  output: "standalone",
  /* config options here */
  reactStrictMode: false,
  allowedDevOrigins: [
    ".space-z.ai",
    "preview-chat-da87851e-b664-4388-9c38-9ba45191d51f.space-z.ai",
    "127.0.0.1",
    "localhost",
  ],
};

export default nextConfig;
