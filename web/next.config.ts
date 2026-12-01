import type { NextConfig } from "next";

// 교재용으로 설정을 최소로 유지합니다.
const nextConfig: NextConfig = {
  // Tailwind CSS v4 를 Turbopack 에서 처리하는 설정 (create-next-app 이 만들어 준 그대로)
  // 예전 주소(/tamra …)로 들어와도 새 주소로 보냅니다. 탐라아라길이 사이트 첫 화면(/)이 되었기 때문입니다.
  async redirects() {
    return [
      { source: "/tamra", destination: "/", permanent: true },
      // 술 도감(/drinks)은 지웠으므로 예전 도감 주소도 첫 화면으로 보냅니다.
      { source: "/tamra/drinks/:id", destination: "/", permanent: true },
      { source: "/drinks/:id", destination: "/", permanent: true },
      // 지도가 첫 화면(/)입니다. 잠깐 쓰던 /map · /about 주소도 첫 화면으로 보냅니다.
      { source: "/map", destination: "/", permanent: true },
      { source: "/about", destination: "/", permanent: true },
    ];
  },
  turbopack: {
    rules: {
      "*.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
};

export default nextConfig;
