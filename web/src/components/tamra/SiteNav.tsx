"use client";
// 맨 위 메뉴(지도 · 추천 · 경험하기). 지금 주소를 보고 해당 메뉴를 채워 보여 줍니다.
// 주소를 알려면 브라우저에서 돌아야 해서(usePathname) layout 에서 떼어 냈습니다.
import Link from "next/link";
import { usePathname } from "next/navigation";
import { TAMRA } from "@/lib/brand";
import { navItem } from "./ui";

const NAV = [
  { href: "/", label: TAMRA.mapNav },
  { href: "/pairing", label: TAMRA.pairingNav },
  { href: "/visit", label: TAMRA.visitTitle },
];

export function SiteNav() {
  const pathname = usePathname();
  return (
    <nav aria-label="메뉴" className="flex flex-wrap gap-2">
      {NAV.map((item) => {
        const current = item.href === "/" ? pathname === "/" : pathname.startsWith(item.href);
        return (
          <Link key={item.href} href={item.href} aria-current={current ? "page" : undefined} className={navItem(current)}>
            {item.label}
          </Link>
        );
      })}
    </nav>
  );
}
