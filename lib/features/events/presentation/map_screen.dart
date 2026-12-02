import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/theme_context.dart';
import '../../../core/theme/tokens.dart';
import '../application/events_providers.dart';
import '../domain/event.dart';
import 'widgets/event_card.dart';
import 'widgets/event_marker.dart';

/// Whether to load OpenStreetMap tiles. Tests turn this off so no network
/// requests are made.
final mapTilesEnabledProvider = Provider<bool>((ref) => true);

/// A city the map can jump to.
class _City {
  const _City(this.name, this.centre, this.zoom);

  final String name;
  final LatLng centre;
  final double zoom;
}

/// Calms the standard OpenStreetMap colours in light mode: partly
/// desaturated with a slight warm cast, so brand pins stand out.
const List<double> _lightTiles = [
  0.75, 0.22, 0.03, 0, 6, //
  0.12, 0.83, 0.03, 0, 2, //
  0.12, 0.22, 0.6, 0, 0, //
  0, 0, 0, 1, 0,
];

/// A designed dark map: tiles are turned to greyscale, inverted and mapped
/// onto the warm charcoal palette, so land sits near the app surface colour
/// and labels read as soft warm grey.
const List<double> _darkTiles = [
  -0.117, -0.393, -0.04, 0, 170, //
  -0.106, -0.358, -0.036, 0, 151, //
  -0.096, -0.322, -0.032, 0, 135, //
  0, 0, 0, 1, 0,
];

const _cities = [
  _City('All cities', LatLng(52.6, -1.9), 6.2),
  _City('London', LatLng(51.505, -0.09), 11),
  _City('Manchester', LatLng(53.49, -2.24), 11.5),
  _City('Bristol', LatLng(51.455, -2.6), 12),
  _City('Birmingham', LatLng(52.482, -1.9), 12.5),
];

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen>
    with SingleTickerProviderStateMixin {
  final _map = MapController();
  late final AnimationController _camera;
  VoidCallback? _cameraListener;
  String? _selectedId;
  _City _city = _cities.first;

  @override
  void initState() {
    super.initState();
    _camera = AnimationController(vsync: this, duration: Motion.slow * 2);
  }

  @override
  void dispose() {
    _camera.dispose();
    _map.dispose();
    super.dispose();
  }

  /// Glides the camera to [target] rather than jumping there.
  void _flyTo(LatLng target, double zoom) {
    final camera = _map.camera;
    final lat = Tween(begin: camera.center.latitude, end: target.latitude);
    final lng = Tween(begin: camera.center.longitude, end: target.longitude);
    final z = Tween(begin: camera.zoom, end: zoom);
    final curve = CurvedAnimation(
      parent: _camera,
      curve: Curves.easeInOutCubic,
    );

    if (_cameraListener != null) _camera.removeListener(_cameraListener!);
    _cameraListener = () => _map.move(
      LatLng(lat.evaluate(curve), lng.evaluate(curve)),
      z.evaluate(curve),
    );
    _camera
      ..addListener(_cameraListener!)
      ..forward(from: 0);
  }

  void _selectCity(_City city) {
    setState(() {
      _city = city;
      _selectedId = null;
    });
    _flyTo(city.centre, city.zoom);
  }

  void _selectEvent(Event event) {
    setState(() => _selectedId = event.id);
    _flyTo(LatLng(event.latitude, event.longitude), _map.camera.zoom);
  }

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(upcomingEventsProvider).value ?? const <Event>[];
    final showTiles = ref.watch(mapTilesEnabledProvider);
    Event? selected;
    for (final event in events) {
      if (event.id == _selectedId) selected = event;
    }

    return Scaffold(
      body: Stack(
        children: [
          ColoredBox(
            color: context.colors.surfaceContainer,
            child: FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter: _cities.first.centre,
                initialZoom: _cities.first.zoom,
                minZoom: 5,
                maxZoom: 18,
                backgroundColor: context.colors.surfaceContainer,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
                onTap: (_, _) => setState(() => _selectedId = null),
              ),
              children: [
                if (showTiles)
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.brasslanternstudios.gather',
                    tileBuilder: (context, tile, _) => ColorFiltered(
                      colorFilter: ColorFilter.matrix(
                        context.isDark ? _darkTiles : _lightTiles,
                      ),
                      child: tile,
                    ),
                  ),
                MarkerLayer(
                  markers: [
                    for (final event in events)
                      Marker(
                        point: LatLng(event.latitude, event.longitude),
                        width: Sizes.marker,
                        height: Sizes.marker + Insets.sm,
                        alignment: Alignment.topCenter,
                        child: EventMarker(
                          event: event,
                          selected: event.id == _selectedId,
                          onTap: () => _selectEvent(event),
                        ),
                      ),
                  ],
                ),
                if (showTiles)
                  const RichAttributionWidget(
                    alignment: AttributionAlignment.bottomLeft,
                    attributions: [
                      TextSourceAttribution('OpenStreetMap contributors'),
                    ],
                  ),
              ],
            ),
          ),
          // Keeps the status bar legible over busy map tiles.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.paddingOf(context).top + Insets.xxl,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      context.colors.surface.withValues(alpha: Opacities.high),
                      context.colors.surface.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(Insets.lg),
              child: _MapHeader(
                count: events.length,
                selected: _city,
                onSelected: _selectCity,
              ),
            ),
          ),
          Positioned(
            left: Insets.lg,
            right: Insets.lg,
            bottom: Insets.lg,
            child: AnimatedSwitcher(
              duration: Motion.medium,
              switchInCurve: Motion.standard,
              switchOutCurve: Motion.standard,
              transitionBuilder: (child, animation) => SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.6),
                  end: Offset.zero,
                ).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: selected == null
                  ? const SizedBox(
                      key: ValueKey('none'),
                      width: double.infinity,
                    )
                  : DecoratedBox(
                      key: ValueKey(selected.id),
                      decoration: BoxDecoration(
                        borderRadius: Radii.lgAll,
                        boxShadow: context.palette.shadowLg,
                      ),
                      child: EventCard(event: selected, heroSource: 'map'),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapHeader extends StatelessWidget {
  const _MapHeader({
    required this.count,
    required this.selected,
    required this.onSelected,
  });

  final int count;
  final _City selected;
  final ValueChanged<_City> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.md, 0, Insets.xs),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest.withValues(alpha: Opacities.high),
        borderRadius: Radii.xlAll,
        boxShadow: context.palette.shadowMd,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: Insets.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: Semantics(
                    header: true,
                    child: Text(
                      'Events near you',
                      style: context.text.titleLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: Insets.sm),
                Text(
                  '$count events',
                  style: context.text.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: Sizes.stepper,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: Insets.lg),
              itemCount: _cities.length,
              separatorBuilder: (_, _) => const SizedBox(width: Insets.sm),
              itemBuilder: (context, index) {
                final city = _cities[index];
                final isSelected = city == selected;
                return Center(
                  child: ChoiceChip(
                    selected: isSelected,
                    onSelected: (_) => onSelected(city),
                    label: Text(city.name),
                    labelStyle: context.text.labelLarge?.copyWith(
                      color: isSelected
                          ? colors.onInverseSurface
                          : colors.onSurface,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
