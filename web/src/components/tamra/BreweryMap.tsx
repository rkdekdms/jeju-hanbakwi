"use client";
// 제주 양조장 지도(Leaflet + OpenStreetMap). 브라우저에서만 동작하므로 SoolExplorer 가 ssr: false 로 불러옵니다.
// 핀 = 양조장 하나(같은 좌표). 핀을 누르면 어두운 말풍선에 양조장 이름 · 술 개수 · 대략 위치 안내, "이 양조장 술만 보기",
// 그리고 네이버 지도 · 카카오맵 길찾기(새 탭, 휴대폰에서는 지도 앱으로 이어짐).
import "leaflet/dist/leaflet.css";
import L from "leaflet";
import { useEffect } from "react";
import { MapContainer, Marker, Popup, TileLayer, ZoomControl, useMap } from "react-leaflet";
import { useText } from "@/hooks/useLang";
import type { BreweryPin } from "@/lib/sool";
import { CallButton } from "./CallButton";
import { CopyAddressButton } from "./CopyAddressButton";
import { DirectionsButtons } from "./DirectionsButtons";

// 지도를 제주도 둘레에 묶어 둡니다. 다른 지역까지 끌려가면 정신없어서입니다.
// 서버 테스트가 양조장 좌표를 위도 33.0~33.7, 경도 126.0~127.0 으로 보장하므로 그보다 조금 넓게 잡았습니다.
// 앱 brewery_map.dart 의 _jejuBounds 와 같은 값이되, 북쪽만 33.95 로 조금 더 엽니다:
// 웹은 핀 위에 말풍선(길찾기 버튼까지)이 떠서, 맨 위쪽 핀을 누르면 지도가 위로 움직여야 말풍선이 잘리지 않습니다.
// (앱은 아래에서 올라오는 창이라 필요 없음)
const JEJU_BOUNDS: L.LatLngBoundsExpression = [
  [32.95, 125.95],
  [33.95, 127.05],
];
// 이보다 더 줄이면 제주도 밖이 너무 많이 보입니다.
const MIN_ZOOM = 9;

// Leaflet 기본 핀 그림은 번들러에서 경로가 깨지기 쉬워, CSS 로 그린 핀(globals.css 의 .tamra-pin)을 씁니다.
function pinIcon(selected: boolean, count: number) {
  return L.divIcon({
    className: "", // Leaflet 기본 흰 네모를 없앱니다
    html: `<div class="tamra-pin${selected ? " is-selected" : ""}"><span>${count}</span></div>`,
    iconSize: [30, 30],
    iconAnchor: [15, 30], // 핀 끝이 좌표를 가리키도록
    popupAnchor: [0, -30],
  });
}

// 핀이 바뀌면(갈래를 고르면) 보이는 핀이 모두 들어오도록 지도 범위를 맞춥니다.
function FitBounds({ pins }: { pins: BreweryPin[] }) {
  const map = useMap();
  useEffect(() => {
    if (pins.length > 1) map.fitBounds(pins.map((p) => [p.lat, p.lng] as [number, number]), { padding: [40, 40], maxZoom: 12 });
    else if (pins.length === 1) map.setView([pins[0].lat, pins[0].lng], 12);
  }, [map, pins]);
  return null;
}

// 핀 하나. 누르면 말풍선만 뜨고 지도 확대는 그대로 둡니다(사용자 요청: 누를 때마다 확대되면 다른 핀을 보기 어려움).
function PinMarker({ pin, selected, onSelect }: { pin: BreweryPin; selected: boolean; onSelect: (pin: BreweryPin) => void }) {
  const t = useText();

  return (
    <Marker position={[pin.lat, pin.lng]} icon={pinIcon(selected, pin.sools.length)} title={pin.name}>
      {/* 앱의 아래 창과 같은 차례: 이름 → 술 수 · 위치 → 주소(복사) → 감귤빛 "이 양조장 술만 보기" → 길찾기 두 버튼.
          어두운 말풍선(globals.css .tamra-popup). 너비를 넉넉히 줘 길찾기 두 버튼이 한 줄에 같은 너비로 들어갑니다.
          말풍선이 지도 밖으로 잘리면 Leaflet 이 지도를 조금 밀어 보이게 합니다(autoPan, 기본값). */}
      <Popup className="tamra-popup" minWidth={260}>
        <div className="space-y-3">
          <div>
            <p className="text-base font-bold text-ivory">{pin.name}</p>
            <p className="text-xs text-ash">{t.mapPinInfo(pin.sools.length, pin.precision === "건물")}</p>
            <p className="mt-1 text-xs text-ash">{pin.address}</p>
            <div className="flex flex-wrap gap-x-4">
              <CopyAddressButton address={pin.address} />
              {pin.phone && <CallButton phone={pin.phone} />}
            </div>
          </div>
          <button type="button" className="tamra-popup-btn" onClick={() => onSelect(pin)}>
            {t.mapOnlyThis}
          </button>
          <DirectionsButtons place={pin} />
        </div>
      </Popup>
    </Marker>
  );
}

type Props = {
  pins: BreweryPin[];
  selectedKey: string | null;
  onSelect: (pin: BreweryPin) => void;
};

export default function BreweryMap({ pins, selectedKey, onSelect }: Props) {
  const t = useText();
  return (
    <MapContainer
      center={[33.38, 126.55]}
      zoom={10}
      minZoom={MIN_ZOOM}
      maxBounds={JEJU_BOUNDS}
      maxBoundsViscosity={1} // 범위 밖으로 끌면 고무줄처럼 늘어나지 않고 바로 멈춥니다
      scrollWheelZoom={false}
      zoomControl={false} // 기본 +/− 버튼은 영어 안내라, 아래에서 고른 언어의 안내로 다시 답니다
      className="z-0 h-full w-full"
    >
      {/* Leaflet 버튼은 처음 만들 때만 안내 글을 읽어서, 언어가 바뀌면 key 로 새로 만듭니다. */}
      <ZoomControl key={t.mapZoomIn} position="topleft" zoomInTitle={t.mapZoomIn} zoomOutTitle={t.mapZoomOut} />
      {/* 지도 바탕: 오름(산) 표시가 수백 개 깔리는 OSM 기본 지도 대신, 도로 · 해안선만 깔끔한 Esri 밝은 회색 지도(키 불필요).
          그 위에 지명 글자 층을 한 장 더 올립니다. 되돌리려면 아래 두 층을 tile.openstreetmap.org 한 층으로. */}
      <TileLayer
        attribution='Tiles &copy; <a href="https://www.esri.com">Esri</a> &mdash; &copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
        url="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{z}/{y}/{x}"
        maxNativeZoom={16}
      />
      <TileLayer
        url="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Reference/MapServer/tile/{z}/{y}/{x}"
        maxNativeZoom={16}
      />
      <FitBounds pins={pins} />
      {pins.map((pin) => (
        <PinMarker key={pin.key} pin={pin} selected={pin.key === selectedKey} onSelect={onSelect} />
      ))}
    </MapContainer>
  );
}
