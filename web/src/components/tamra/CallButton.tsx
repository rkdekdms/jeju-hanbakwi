// 양조장에 전화를 거는 작은 링크(앱 links.dart 의 CallButton 과 같음).
// 번호를 그대로 보여 줘서 누르기 전에 어디로 거는지 알 수 있게 합니다. 휴대폰에서는 전화 앱이 번호가 입력된 채로 열립니다.
import { useText } from "@/hooks/useLang";
import { telHref } from "@/lib/sool";

export function CallButton({ phone }: { phone: string }) {
  const t = useText();
  return (
    <a
      href={telHref(phone)}
      aria-label={t.callPhone(phone)}
      title={t.callPhone(phone)}
      // 지도 말풍선 안에서는 Leaflet 의 기본 링크색(파랑)이 더 강해서 ! 로 감귤색을 지킵니다.
      className="inline-flex min-h-9 items-center gap-1.5 text-sm font-semibold !text-amber hover:underline"
    >
      <span aria-hidden="true">☎</span>
      {phone}
    </a>
  );
}
