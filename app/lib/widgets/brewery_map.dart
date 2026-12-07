import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../app_scope.dart';
import '../directions.dart';
import '../sool_utils.dart';
import '../theme.dart';
import 'links.dart';

/// 제주 양조장 지도(OpenStreetMap). 핀 = 양조장 하나(같은 좌표), 핀 안의 숫자 = 그곳 술 수.
/// 핀을 누르면 아래 창에 양조장 이름 · 술 개수 · 대략 위치 안내와 "이 양조장 술만 보기",
/// 그리고 네이버 지도 · 카카오맵 길찾기 버튼.
/// 갈래를 바꾸면 부르는 쪽이 [key] 를 바꿔, 보이는 핀이 모두 들어오도록 지도 범위를 다시 맞춥니다.
/// 지도는 제주도 둘레에 묶어 두고, 왼쪽 위 +/− 버튼으로 확대 · 축소합니다.
class BreweryMap extends StatefulWidget {
  const BreweryMap({
    super.key,
    required this.pins,
    required this.selectedKey,
    required this.onSelect,
  });
  final List<BreweryPin> pins;
  final String? selectedKey;
  final ValueChanged<BreweryPin> onSelect;

  @override
  State<BreweryMap> createState() => _BreweryMapState();
}

class _BreweryMapState extends State<BreweryMap> {
  static const _jejuCenter = LatLng(33.38, 126.55);

  // 다른 지역까지 끌려가면 정신없어서, 지도 가운데가 제주도 둘레를 벗어나지 못하게 합니다.
  // 서버 테스트가 양조장 좌표를 위도 33.0~33.7, 경도 126.0~127.0 으로 보장하므로 그보다 조금 넓게 잡았습니다.
  // 웹 BreweryMap.tsx 의 JEJU_BOUNDS 와 같은 값입니다.
  static final _jejuBounds = LatLngBounds(
    const LatLng(32.95, 125.95),
    const LatLng(33.75, 127.05),
  );
  static const _minZoom = 9.0; // 이보다 더 줄이면 제주도 밖이 너무 많이 보입니다
  static const _maxZoom = 18.0;

  final _map = MapController();

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  void _zoomBy(double step) {
    final camera = _map.camera;
    _map.move(camera.center, (camera.zoom + step).clamp(_minZoom, _maxZoom));
  }

  @override
  Widget build(BuildContext context) {
    final pins = widget.pins;
    final points = [for (final p in pins) LatLng(p.lat, p.lng)];
    return FlutterMap(
      mapController: _map,
      options: MapOptions(
        initialCenter: points.length == 1 ? points.first : _jejuCenter,
        initialZoom: points.length == 1 ? 12 : 9.5,
        minZoom: _minZoom,
        maxZoom: _maxZoom,
        // 가운데만 묶습니다(contain 은 넓은 화면에서 제주도보다 화면이 커지면 지도가 움직이지 않음).
        cameraConstraint: CameraConstraint.containCenter(bounds: _jejuBounds),
        // 핀이 둘 이상이면 모두 보이게 맞춥니다(너무 가까이 들어가지 않게 12까지).
        initialCameraFit: points.length > 1
            ? CameraFit.coordinates(
                coordinates: points,
                padding: const EdgeInsets.all(40),
                maxZoom: 12,
              )
            : null,
        // 돌리기는 끕니다. 마우스 휠 확대도 끕니다: 화면을 굴리다 지도 위를 지나면 지도가 세계지도까지 줄어들어서(웹도 같음).
        // 휴대폰의 두 손가락 확대 · 끌기는 그대로 됩니다.
        interactionOptions: const InteractionOptions(
          flags:
              InteractiveFlag.all &
              ~InteractiveFlag.rotate &
              ~InteractiveFlag.scrollWheelZoom,
        ),
      ),
      children: [
        // 지도 바탕: 오름(산) 표시가 수백 개 깔리는 OSM 기본 지도 대신, 도로 · 해안선만 깔끔한 Esri 밝은 회색 지도(키 불필요).
        // 그 위에 지명 글자 층을 한 장 더 올립니다. 되돌리려면 아래 두 층을 tile.openstreetmap.org 한 층으로.
        TileLayer(
          urlTemplate:
              'https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{z}/{y}/{x}',
          userAgentPackageName: 'com.goldmagnet.jejuhanbakwi',
          maxNativeZoom: 16,
        ),
        TileLayer(
          urlTemplate:
              'https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Reference/MapServer/tile/{z}/{y}/{x}',
          userAgentPackageName: 'com.goldmagnet.jejuhanbakwi',
          maxNativeZoom: 16,
        ),
        MarkerLayer(
          markers: [
            for (final pin in pins)
              Marker(
                point: LatLng(pin.lat, pin.lng),
                width: 36,
                height: 36,
                alignment: Alignment.topCenter, // 핀 끝이 좌표를 가리키도록
                child: _Pin(
                  pin: pin,
                  selected: pin.key == widget.selectedKey,
                  // 누르면 창만 띄우고 지도 확대는 그대로 둡니다(사용자 요청 — 웹과 같음).
                  onTap: () => _showPin(context, pin),
                ),
              ),
          ],
        ),
        // 확대 · 축소 버튼. 마우스 휠 확대를 꺼 두었으므로 컴퓨터에서는 이 버튼으로 크기를 바꿉니다.
        Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ZoomButton(
                  icon: Icons.add,
                  label: context.strings.mapZoomIn,
                  onTap: () => _zoomBy(1),
                ),
                const SizedBox(height: 4),
                _ZoomButton(
                  icon: Icons.remove,
                  label: context.strings.mapZoomOut,
                  onTap: () => _zoomBy(-1),
                ),
              ],
            ),
          ),
        ),
        // 지도 자료 출처(OSM 이용 조건). 좁은 화면에서도 넘치지 않게 글자를 줄여 오른쪽 아래에 둡니다.
        Align(
          alignment: Alignment.bottomRight,
          child: GestureDetector(
            onTap: () =>
                openLink(context, 'https://www.openstreetmap.org/copyright'),
            child: Container(
              color: AppColors.night.withValues(alpha: 0.75),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: const FittedBox(
                child: Text(
                  '© Esri · OpenStreetMap contributors',
                  style: TextStyle(fontSize: 11, color: AppColors.ivoryMuted),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showPin(BuildContext context, BreweryPin pin) {
    final s = context.strings;
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        // 낮은 화면(가로로 돌린 휴대폰 등)에서는 창이 화면 높이를 넘을 수 있어 굴려 보게 합니다.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(pin.name, style: AppText.section),
              const SizedBox(height: 6),
              Text(
                s.pinSummary(pin.sools.length, pin.precision == '건물'),
                style: AppText.small,
              ),
              const SizedBox(height: 4),
              Text(pin.address, style: AppText.small),
              // 버튼 글 앞의 여백만큼 왼쪽으로 당겨, 아이콘이 주소 글과 같은 줄에 맞춰 보이게 합니다.
              Transform.translate(
                offset: const Offset(-8, 0),
                child: Wrap(
                  children: [
                    CopyAddressButton(pin.address),
                    if (pin.phone.isNotEmpty) CallButton(pin.phone),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(sheet).pop();
                    widget.onSelect(pin);
                  },
                  child: Text(s.mapOnlyThis),
                ),
              ),
              const SizedBox(height: 16),
              Text(s.directionsLabel, style: AppText.small),
              const SizedBox(height: 8),
              // 길찾기 두 개는 같은 너비로 나란히 둡니다(한쪽만 커 보이면 어느 앱을 권하는 것처럼 보여서).
              // 창은 닫지 않습니다: 지도 앱에서 돌아왔을 때 다른 쪽 버튼도 바로 누를 수 있게.
              _DirectionsButtons(
                naver: _DirectionsButton(
                  badge: const _MapBadge(
                    letter: 'N',
                    color: AppColors.naver,
                    ink: Colors.white,
                  ),
                  label: s.directionsNaver,
                  fullLabel: s.directionsNaverA11y,
                  onPressed: () => openAppOrWeb(
                    context,
                    naverAppUri(pin.name, pin.lat, pin.lng),
                    naverWebUri(pin.name, pin.lat, pin.lng),
                  ),
                ),
                kakao: _DirectionsButton(
                  badge: const _MapBadge(
                    letter: 'K',
                    color: AppColors.kakao,
                    ink: AppColors.kakaoInk,
                  ),
                  label: s.directionsKakao,
                  fullLabel: s.directionsKakaoA11y,
                  onPressed: () => openAppOrWeb(
                    context,
                    kakaoAppUri(pin.lat, pin.lng),
                    kakaoWebUri(pin.name, pin.lat, pin.lng),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 길찾기 버튼 두 개를 같은 너비로 나란히. 창 안쪽 너비가 300 보다 좁으면(320 휴대폰 등)
/// 나란히 두면 글이 잘리므로 위아래로 쌓고 각각 꽉 채웁니다.
class _DirectionsButtons extends StatelessWidget {
  const _DirectionsButtons({required this.naver, required this.kakao});
  final Widget naver;
  final Widget kakao;

  static const _gap = 8.0;
  static const _stackBelow = 300.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < _stackBelow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              naver,
              const SizedBox(height: _gap),
              kakao,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: naver),
            const SizedBox(width: _gap),
            Expanded(child: kakao),
          ],
        );
      },
    );
  }
}

/// 길찾기 버튼 하나: 알약 테두리(테마) + 앞의 작은 지도 앱 표시 + 짧은 이름.
/// 버튼 글은 짧게 두되, 화면 읽기 프로그램과 툴팁에는 "…로 길찾기" 처럼 뜻을 다 알려 줍니다.
class _DirectionsButton extends StatelessWidget {
  const _DirectionsButton({
    required this.badge,
    required this.label,
    required this.fullLabel,
    required this.onPressed,
  });
  final Widget badge;
  final String label;
  final String fullLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: fullLabel,
      excludeFromSemantics: true, // 아래 Semantics 가 같은 글을 읽어 주므로 두 번 읽지 않게
      // OutlinedButton.icon 은 왼쪽 여백(16)이 오른쪽(24)보다 좁아 내용이 왼쪽으로 쏠려 보였습니다.
      // 그래서 좌우 여백을 같게 두고, 표시 + 이름 묶음을 알약 한가운데에 놓습니다.
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            badge,
            const SizedBox(width: 8),
            Flexible(
              child: Semantics(
                label: fullLabel,
                excludeSemantics: true,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 지도 앱 표시: 20×20 둥근 네모에 굵은 첫 글자(네이버 N · 카카오 K). 색은 각 서비스의 브랜드 색입니다.
class _MapBadge extends StatelessWidget {
  const _MapBadge({
    required this.letter,
    required this.color,
    required this.ink,
  });
  final String letter;
  final Color color;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 20,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          letter,
          style: TextStyle(
            fontSize: 12,
            height: 1,
            fontWeight: FontWeight.w800,
            color: ink,
          ),
        ),
      ),
    );
  }
}

/// 지도 위 +/− 버튼 하나. 지도를 덜 가리게 40 크기로 두되, 손가락으로 누를 수 있는 정도는 남깁니다.
class _ZoomButton extends StatelessWidget {
  const _ZoomButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.night,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.soft)),
        side: BorderSide(color: AppColors.nightLine),
      ),
      child: IconButton(
        onPressed: onTap,
        tooltip: label,
        icon: Icon(icon, color: AppColors.ivory, size: 20),
        // 안드로이드는 누를 자리를 최소 48 로 늘리므로(tapTargetSize), 줄여 두어야 40 이 그대로 보입니다.
        style: IconButton.styleFrom(
          fixedSize: const Size(40, 40),
          minimumSize: const Size(40, 40),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}

/// 감귤빛 물방울 모양 핀(웹 .tamra-pin). 고른 핀은 밝은 색으로 바뀝니다.
class _Pin extends StatelessWidget {
  const _Pin({required this.pin, required this.selected, required this.onTap});
  final BreweryPin pin;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: context.strings.pinLabel(pin.name, pin.sools.length),
      child: GestureDetector(
        onTap: onTap,
        child: Transform.rotate(
          angle: -0.785398, // -45도: 네모의 한 모서리를 아래로 돌려 물방울처럼
          child: Container(
            decoration: BoxDecoration(
              color: selected ? AppColors.ivory : AppColors.amber,
              border: Border.all(color: AppColors.night, width: 2),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
            ),
            child: Transform.rotate(
              angle: 0.785398,
              child: Center(
                child: Text(
                  '${pin.sools.length}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.night,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
