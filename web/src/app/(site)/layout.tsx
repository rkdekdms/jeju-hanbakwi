// 제주 한 바퀴 화면들의 공통 틀: 흰 머리글 + 가운데 본문.
// (site) 처럼 괄호로 감싼 폴더 이름은 주소에 나타나지 않습니다. 첫 화면 주소는 그대로 "/" 입니다.
import { BRAND } from "@/lib/brand";

export default function SiteLayout({ children }: { children: React.ReactNode }) {
  return (
    <>
      <header className="border-b border-line bg-surface">
        <div className="mx-auto flex h-14 max-w-6xl items-center px-4">
          <span className="text-lg font-extrabold text-primary">{BRAND.name}</span>
        </div>
      </header>
      <main className="mx-auto w-full max-w-6xl px-4 pb-12 pt-6">{children}</main>
    </>
  );
}
