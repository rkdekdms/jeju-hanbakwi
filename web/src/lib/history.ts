// 홈(/)의 "제주 술의 역사" 임시 데이터. 항목마다 근거(출처 링크)를 붙입니다.
// 확실하지 않은 이야기(예: 증류법이 제주에 들어온 때)는 "통설", "~라고 봅니다"처럼 단정하지 않고 적습니다.
// 전국에 해당하는 일(1934 · 1965)은 그렇다고 밝혀 적습니다. 서버로 옮기기 전까지 여기서 고칩니다.

export type HistorySource = { name: string; url: string };

export type HistoryEntry = {
  when: string; // 화면 왼쪽에 크게 보일 때
  title: string;
  body: string;
  sources: HistorySource[];
};

const ENCY_OMEGI = { name: "한국민족문화대백과사전 「성읍 민속마을 오메기술」", url: "https://encykorea.aks.ac.kr/Article/E0029487" };
const ENCY_GOSORI = { name: "한국민족문화대백과사전 「고소리술」", url: "https://encykorea.aks.ac.kr/Article/E0003753" };

export const JEJU_SOOL_HISTORY: HistoryEntry[] = [
  {
    when: "고려 말",
    title: "불로 내린 술, 아라길",
    body: "술을 끓여 이슬처럼 받아 내는 증류 기술은 원(몽골)을 거쳐 한반도에 들어왔다고 보는 것이 통설입니다. 고려 문인 이색은 이 술을 '아라길(阿剌吉)'이라 적었습니다.",
    sources: [{ name: "우리술 이야기 「고려에서 시작된 아라길(阿剌吉, 소주) 이야기」", url: "https://brunch.co.kr/@koreasool/329" }],
  },
  {
    when: "섬의 살림",
    title: "쌀 대신 좁쌀로",
    body: "논이 귀한 제주에서는 차조 가루로 오메기떡을 빚어 누룩과 함께 오메기술을 담갔습니다. 이 술을 소줏고리(고소리)로 내리면 증류주 고소리술이 됩니다.",
    sources: [ENCY_OMEGI, ENCY_GOSORI],
  },
  {
    when: "1934",
    title: "집에서 빚던 술이 끊기다",
    body: "자가용 양조 면허가 폐지되어 집에서 술을 빚는 일이 금지되고 양조장 제도로 바뀌었습니다. 전국의 가양주가 이때 크게 끊겼습니다.",
    sources: [{ name: "매일신문 (2012-06-22)", url: "https://www.imaeil.com/page/view/2012062207380014876" }],
  },
  {
    when: "1965",
    title: "곡물 술을 막은 양곡관리법",
    body: "식량이 모자라던 때, 쌀 같은 양곡으로 술을 빚거나 증류식 소주를 만드는 일이 전국에서 막혔습니다. 희석식 소주가 그 자리를 채웠습니다.",
    sources: [{ name: "매일신문 (2012-06-22)", url: "https://www.imaeil.com/page/view/2012062207380014876" }],
  },
  {
    when: "1990",
    title: "오메기술, 무형문화재가 되다",
    body: "성읍민속마을 오메기술이 제주도 무형문화재로 지정되었습니다. 좁쌀 · 누룩 · 물 말고는 넣지 않고 빚습니다.",
    sources: [ENCY_OMEGI],
  },
  {
    when: "1995",
    title: "고소리술도 문화재로",
    body: "오메기술을 증류한 고소리술이 제주도 무형문화재로 지정되었습니다.",
    sources: [ENCY_GOSORI],
  },
  {
    when: "지금",
    title: "다시 빚는 제주의 술",
    body: "공공데이터에는 제주 양조장 16곳의 술 40가지가 올라 있습니다. 좁쌀 술과 고소리술에 감귤 · 메밀 같은 제주의 재료로 빚은 술이 함께 있습니다.",
    sources: [{ name: "공공데이터포털 「한국농수산식품유통공사_전통주정보」", url: "https://www.data.go.kr/data/15048755/fileData.do" }],
  },
];
