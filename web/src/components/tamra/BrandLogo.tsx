// 탐라아라길 로고: 붓글씨 이름 위에 한라산 능선과 감귤빛 해.
// 본문 글자와 달라 보이도록 그림(public/logo.png)으로 둡니다. 앱 assets/images/logo.png 와 같은 파일입니다.
// 그림 안 글자는 화면 읽기 프로그램이 못 읽으므로 alt 에 서비스 이름을 넣습니다.
import Image from "next/image";

// 그림 원본 크기(가로 731 × 세로 308). 높이만 정하면 가로는 비율대로 따라갑니다.
const WIDTH = 731;
const HEIGHT = 308;

export function BrandLogo({ name, className = "h-12 w-auto" }: { name: string; className?: string }) {
  return <Image src="/logo.png" alt={name} width={WIDTH} height={HEIGHT} priority className={className} />;
}
