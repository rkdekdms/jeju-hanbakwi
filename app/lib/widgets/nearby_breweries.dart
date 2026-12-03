import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../controllers/nearby_controller.dart';
import '../nearby.dart';
import '../sool_utils.dart';
import '../theme.dart';
import 'night_chip.dart';

/// 지도 아래 "내 위치에서 가까운 양조장"(웹 NearbyBreweries.tsx 와 같은 차례).
/// 버튼을 누르면 위치를 묻고, 지금 지도에 있는 양조장([pins], 갈래 · 검색 반영)을 직선거리 가까운 순으로 보여 줍니다.
/// 한 곳을 누르면 지도에서 그 양조장을 고른 것과 같습니다([onSelect]).
class NearbyBreweries extends StatefulWidget {
  const NearbyBreweries({super.key, required this.pins, required this.onSelect});
  final List<BreweryPin> pins;
  final ValueChanged<BreweryPin> onSelect;

  @override
  State<NearbyBreweries> createState() => _NearbyBreweriesState();
}

class _NearbyBreweriesState extends State<NearbyBreweries> {
  late final NearbyController _c = NearbyController(AppScope.of(context).locator);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return ListenableBuilder(
      listenable: _c,
      builder: (context, _) {
        switch (_c.status) {
          case NearbyStatus.idle || NearbyStatus.loading:
            final loading = _c.status == NearbyStatus.loading;
            return Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                NightChip(
                  label: loading ? s.nearbyLoading : s.nearbyButton,
                  selected: false,
                  onTap: loading ? () {} : _c.locate,
                ),
                Text(s.nearbyPrivacy, style: const TextStyle(fontSize: 12, color: AppColors.ash)),
              ],
            );
          case NearbyStatus.denied || NearbyStatus.unavailable:
            return Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _c.status == NearbyStatus.denied ? s.nearbyDenied : s.nearbyUnavailable,
                  style: const TextStyle(color: AppColors.amber, fontSize: 14),
                ),
                NightChip(label: s.nearbyRetry, selected: false, onTap: _c.locate),
              ],
            );
          case NearbyStatus.ready:
            return _List(here: _c.here!, pins: widget.pins, onSelect: widget.onSelect, onClose: _c.reset);
        }
      },
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.here, required this.pins, required this.onSelect, required this.onClose});
  final GeoPoint here;
  final List<BreweryPin> pins;
  final ValueChanged<BreweryPin> onSelect;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final nearest = nearestBreweries(pins, here);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 16),
      decoration: BoxDecoration(
        color: AppColors.nightCard,
        border: Border.all(color: AppColors.nightLine),
        borderRadius: BorderRadius.circular(AppRadius.soft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(s.nearbyTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              TextButton(onPressed: onClose, child: Text(s.nearbyClose)),
            ],
          ),
          if (!isInJeju(here))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(s.nearbyOutside, style: const TextStyle(color: AppColors.amber, fontSize: 14)),
            ),
          if (nearest.isEmpty)
            Text(s.nearbyEmpty, style: AppText.small)
          else
            for (final (i, item) in nearest.indexed)
              Semantics(
                button: true,
                label: s.nearbyPick(item.pin.name, formatKm(item.km)),
                excludeSemantics: true,
                child: InkWell(
                  onTap: () => onSelect(item.pin),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 24,
                          child: Text('${i + 1}', style: const TextStyle(color: AppColors.ash, fontSize: 14)),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.pin.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                              Text(
                                item.pin.address,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12, color: AppColors.ash),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatKm(item.km),
                          style: const TextStyle(color: AppColors.amber, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          const SizedBox(height: 4),
          Text(s.nearbyNote, style: const TextStyle(fontSize: 12, color: AppColors.ash)),
        ],
      ),
    );
  }
}
