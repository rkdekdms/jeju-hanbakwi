import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../brand.dart';
import '../sool_utils.dart';
import '../theme.dart';
import 'links.dart';

/// 제주 양조장 지도(OpenStreetMap). 핀 = 양조장 하나(같은 좌표), 핀 안의 숫자 = 그곳 술 수.
/// 핀을 누르면 아래 창에 양조장 이름 · 술 개수 · 대략 위치 안내와 "이 양조장 술만 보기".
/// 갈래를 바꾸면 부르는 쪽이 [key] 를 바꿔, 보이는 핀이 모두 들어오도록 지도 범위를 다시 맞춥니다.
class BreweryMap extends StatelessWidget {
  const BreweryMap({super.key, required this.pins, required this.selectedKey, required this.onSelect});
  final List<BreweryPin> pins;
  final String? selectedKey;
  final ValueChanged<BreweryPin> onSelect;

  static const _jejuCenter = LatLng(33.38, 126.55);

  @override
  Widget build(BuildContext context) {
    final points = [for (final p in pins) LatLng(p.lat, p.lng)];
    return FlutterMap(
      options: MapOptions(
        initialCenter: points.length == 1 ? points.first : _jejuCenter,
        initialZoom: points.length == 1 ? 12 : 9.5,
        // 핀이 둘 이상이면 모두 보이게 맞춥니다(너무 가까이 들어가지 않게 12까지).
        initialCameraFit: points.length > 1
            ? CameraFit.coordinates(coordinates: points, padding: const EdgeInsets.all(40), maxZoom: 12)
            : null,
        // 돌리기는 끕니다. 마우스 휠 확대도 끕니다: 화면을 굴리다 지도 위를 지나면 지도가 세계지도까지 줄어들어서(웹도 같음).
        // 휴대폰의 두 손가락 확대 · 끌기는 그대로 됩니다.
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate & ~InteractiveFlag.scrollWheelZoom,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.goldmagnet.jejuhanbakwi',
        ),
        MarkerLayer(
          markers: [
            for (final pin in pins)
              Marker(
                point: LatLng(pin.lat, pin.lng),
                width: 36,
                height: 36,
                alignment: Alignment.topCenter, // 핀 끝이 좌표를 가리키도록
                child: _Pin(pin: pin, selected: pin.key == selectedKey, onTap: () => _showPin(context, pin)),
              ),
          ],
        ),
        // 지도 자료 출처(OSM 이용 조건). 좁은 화면에서도 넘치지 않게 글자를 줄여 오른쪽 아래에 둡니다.
        Align(
          alignment: Alignment.bottomRight,
          child: GestureDetector(
            onTap: () => openLink(context, 'https://www.openstreetmap.org/copyright'),
            child: Container(
              color: AppColors.night.withValues(alpha: 0.75),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: const FittedBox(
                child: Text(
                  '© OpenStreetMap contributors',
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
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(pin.name, style: AppText.section),
              const SizedBox(height: 6),
              Text('술 ${pin.sools.length}가지 · ${pin.precision == '건물' ? '주소 위치' : '대략 위치'}', style: AppText.small),
              const SizedBox(height: 4),
              Text(pin.address, style: AppText.small),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(sheet).pop();
                    onSelect(pin);
                  },
                  child: const Text(Brand.mapOnlyThis),
                ),
              ),
            ],
          ),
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
      label: '${pin.name}, 술 ${pin.sools.length}가지',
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
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.night),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
