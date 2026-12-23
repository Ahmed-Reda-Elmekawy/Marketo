import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart' hide Banner;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/banner.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';

/// Address resolved from the map pin (OpenStreetMap / Nominatim).
class MapLocation {
  const MapLocation({
    required this.lat,
    required this.lng,
    this.street = '',
    this.building = '',
    this.landmark = '',
    this.cityAr = '',
    this.cityEn = '',
    this.governorateAr = '',
    this.governorateEn = '',
    this.resolved = true,
  });

  final double lat;
  final double lng;
  final String street;
  final String building;
  final String landmark;
  final String cityAr;
  final String cityEn;
  final String governorateAr;
  final String governorateEn;
  final bool resolved;

  String coords(AppLocalizations l10n) => l10n.t(
        'pick-on-map.coords',
        args: <String, String>{
          'lat': lat.toStringAsFixed(5),
          'lng': lng.toStringAsFixed(5),
        },
      );

  String display(AppLocalizations l10n) {
    final String city = cityAr.isNotEmpty ? cityAr : cityEn;
    if (street.isNotEmpty) {
      return city.isEmpty ? street : '$street — $city';
    }
    return coords(l10n);
  }

  String meta(AppLocalizations l10n) {
    final List<String> parts = <String>[
      if (building.isNotEmpty) building,
      if (landmark.isNotEmpty) landmark,
      if (governorateAr.isNotEmpty) governorateAr,
    ];
    return parts.isEmpty ? coords(l10n) : parts.join(' · ');
  }
}

/// Pick on map (frame 29): real OpenStreetMap tiles with a centre pin, a
/// search field over Nominatim, the resolved address card and confirm/edit.
class PickOnMapPage extends StatefulWidget {
  const PickOnMapPage({this.initial, super.key});

  final LatLng? initial;

  @override
  State<PickOnMapPage> createState() => _PickOnMapPageState();
}

class _PickOnMapPageState extends State<PickOnMapPage> {
  static const LatLng _defaultCenter = LatLng(30.0444, 31.2357);

  final MapController _mapController = MapController();
  final TextEditingController _search = TextEditingController();
  Timer? _debounce;

  late LatLng _center = widget.initial ?? _defaultCenter;
  MapLocation? _resolved;
  bool _locating = true;
  bool _offline = false;
  bool _geocodeFailed = false;
  bool _searching = false;
  bool _noResults = false;
  int _reverseSeq = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reverse(_center));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onPositionChanged(MapCamera camera, bool hasGesture) {
    if (!hasGesture) {
      return;
    }
    _center = camera.center;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 650), () {
      if (mounted) {
        _reverse(_center);
      }
    });
  }

  Future<Map<String, dynamic>?> _getJson(Uri uri) async {
    final http.Response response = await http.get(
      uri,
      headers: const <String, String>{
        'User-Agent': 'Marketo/1.0 (com.elmekawy.marketo)',
        'Accept-Language': 'ar,en;q=0.8',
      },
    ).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      return null;
    }
    final Object? decoded = jsonDecode(utf8.decode(response.bodyBytes));
    return decoded is Map<String, dynamic> ? decoded : null;
  }

  Future<void> _reverse(LatLng point) async {
    final int seq = ++_reverseSeq;
    if (!mounted) {
      return;
    }
    setState(() {
      _locating = true;
      _geocodeFailed = false;
    });
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Uri uri = Uri.https(
      'nominatim.openstreetmap.org',
      '/reverse',
      <String, String>{
        'format': 'jsonv2',
        'lat': '${point.latitude}',
        'lon': '${point.longitude}',
        'zoom': '18',
        'addressdetails': '1',
        'accept-language': l10n.languageCode,
      },
    );
    try {
      final Map<String, dynamic>? data = await _getJson(uri);
      if (!mounted || seq != _reverseSeq) {
        return;
      }
      if (data == null || data['error'] != null) {
        setState(() {
          _locating = false;
          _geocodeFailed = true;
          _offline = false;
          _resolved = null;
        });
        return;
      }
      final Map<String, dynamic> address =
          (data['address'] as Map<String, dynamic>?) ?? <String, dynamic>{};
      String pick(List<String> keys) {
        for (final String key in keys) {
          final String value = '${address[key] ?? ''}'.trim();
          if (value.isNotEmpty) {
            return value;
          }
        }
        return '';
      }

      final String road =
          pick(<String>['road', 'pedestrian', 'footway', 'path', 'street']);
      final String displayName = '${data['display_name'] ?? ''}';
      final String fallbackStreet = road.isNotEmpty
          ? road
          : (displayName.contains(',')
              ? displayName.split(',').first.trim()
              : displayName.trim());
      final String city = pick(<String>[
        'city',
        'town',
        'village',
        'municipality',
        'hamlet',
        'county',
      ]);
      final String state = pick(<String>['state', 'region', 'province']);
      final MapLocation location = MapLocation(
        lat: point.latitude,
        lng: point.longitude,
        street: fallbackStreet,
        building: pick(<String>['house_number', 'building']),
        landmark: pick(<String>['suburb', 'neighbourhood', 'quarter', 'road']),
        cityAr: city,
        cityEn: city,
        governorateAr: state,
        governorateEn: state,
      );
      setState(() {
        _locating = false;
        _offline = false;
        _geocodeFailed = false;
        _resolved = location;
      });
    } on SocketException {
      _markOffline(seq);
    } on TimeoutException {
      _markOffline(seq);
    } on http.ClientException {
      _markOffline(seq);
    } on FormatException {
      if (mounted && seq == _reverseSeq) {
        setState(() {
          _locating = false;
          _geocodeFailed = true;
          _offline = false;
          _resolved = null;
        });
      }
    } catch (_) {
      if (mounted && seq == _reverseSeq) {
        setState(() {
          _locating = false;
          _geocodeFailed = true;
          _offline = false;
          _resolved = null;
        });
      }
    }
  }

  void _markOffline(int seq) {
    if (!mounted || seq != _reverseSeq) {
      return;
    }
    setState(() {
      _locating = false;
      _offline = true;
      _geocodeFailed = false;
      _resolved = null;
    });
  }

  Future<void> _runSearch() async {
    final String query = _search.text.trim();
    if (query.isEmpty || _searching) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _searching = true;
      _noResults = false;
    });
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Uri uri = Uri.https(
      'nominatim.openstreetmap.org',
      '/search',
      <String, String>{
        'format': 'jsonv2',
        'q': query,
        'countrycodes': 'eg',
        'limit': '1',
        'accept-language': l10n.languageCode,
      },
    );
    try {
      final http.Response response = await http.get(
        uri,
        headers: const <String, String>{
          'User-Agent': 'Marketo/1.0 (com.elmekawy.marketo)',
          'Accept-Language': 'ar,en;q=0.8',
        },
      ).timeout(const Duration(seconds: 12));
      if (!mounted) {
        return;
      }
      if (response.statusCode != 200) {
        setState(() {
          _searching = false;
          _noResults = true;
        });
        return;
      }
      final Object? decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final List<dynamic> results =
          decoded is List<dynamic> ? decoded : <dynamic>[];
      if (results.isEmpty) {
        setState(() {
          _searching = false;
          _noResults = true;
          _offline = false;
        });
        return;
      }
      final Map<String, dynamic> first =
          results.first as Map<String, dynamic>;
      final double lat = double.tryParse('${first['lat']}') ?? _center.latitude;
      final double lng = double.tryParse('${first['lon']}') ?? _center.longitude;
      final LatLng target = LatLng(lat, lng);
      setState(() {
        _searching = false;
        _noResults = false;
        _offline = false;
      });
      _center = target;
      _mapController.move(target, 16);
      await _reverse(target);
    } on SocketException {
      if (mounted) {
        setState(() {
          _searching = false;
          _offline = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _searching = false;
          _noResults = true;
        });
      }
    }
  }

  void _recenter() {
    _center = _defaultCenter;
    _mapController.move(_defaultCenter, 15);
    _reverse(_defaultCenter);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MapLocation? resolved = _resolved;
    final bool canConfirm =
        resolved != null && !_locating && !_offline && !_geocodeFailed;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            MarketoAppBar(
              showBack: true,
              onBack: () => Navigator.of(context).pop(),
              title: l10n.t('pick-on-map.title'),
            ),
            Expanded(
              child: Stack(
                children: <Widget>[
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _center,
                      initialZoom: 15,
                      minZoom: 3,
                      maxZoom: 19,
                      onPositionChanged: _onPositionChanged,
                    ),
                    children: <Widget>[
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.elmekawy.marketo',
                      ),
                      MarkerLayer(
                        markers: <Marker>[
                          Marker(
                            point: _center,
                            width: 250,
                            height: 100,
                            alignment: Alignment.bottomCenter,
                            child: _PinWithBubble(
                              bubble: _locating
                                  ? l10n.t('pick-on-map.locating')
                                  : (resolved != null
                                      ? resolved.display(l10n)
                                      : l10n.t('pick-on-map.noFix')),
                              pulse: _locating,
                            ),
                          ),
                        ],
                      ),
                      if (_offline)
                        const ColoredBox(color: Color(0x66F1F5F9)),
                    ],
                  ),
                  Positioned(
                    top: 12,
                    left: 16,
                    right: 16,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(AppSpacing.radius),
                        border: Border.all(color: AppColors.border),
                        boxShadow: const <BoxShadow>[
                          BoxShadow(
                            color: Color(0x140F172A),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: SizedBox(
                        height: 44,
                        child: TextField(
                          controller: _search,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (_) => _runSearch(),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                          decoration: InputDecoration(
                            hintText: l10n.t('pick-on-map.search'),
                            hintStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.subtle,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              size: 19,
                              color: AppColors.muted,
                            ),
                            suffixIcon: _searching
                                ? const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_noResults)
                    Positioned(
                      top: 64,
                      left: 16,
                      right: 16,
                      child: Banner(
                        message: l10n.t('pick-on-map.searchNoResults'),
                        tone: BannerTone.warn,
                      ),
                    ),
                  PositionedDirectional(
                    bottom: 40,
                    end: 16,
                    child: CircleIconButton(
                      icon: Icons.my_location_rounded,
                      tooltip: l10n.t('pick-on-map.recenter'),
                      onPressed: _recenter,
                    ),
                  ),
                  PositionedDirectional(
                    bottom: 8,
                    start: 10,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.card.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        child: Text(
                          l10n.t('pick-on-map.attribution'),
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.inkSoft,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                color: AppColors.card,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppColors.accentTint,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.location_on_rounded,
                              size: 19,
                              color: AppColors.accent,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  _locating
                                      ? l10n.t('pick-on-map.locating')
                                      : (resolved != null
                                          ? resolved.display(l10n)
                                          : (_geocodeFailed
                                              ? l10n.t('pick-on-map.geocodeFailed')
                                              : l10n.t('pick-on-map.noFix'))),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  resolved != null
                                      ? resolved.meta(l10n)
                                      : l10n.t(
                                          'pick-on-map.coords',
                                          args: <String, String>{
                                            'lat':
                                                _center.latitude.toStringAsFixed(5),
                                            'lng': _center.longitude
                                                .toStringAsFixed(5),
                                          },
                                        ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.muted,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (resolved != null) ...<Widget>[
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: () => Navigator.of(context).pop(resolved),
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 4,
                                ),
                                child: Text(
                                  l10n.t('pick-on-map.edit'),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.accent,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (_offline) ...<Widget>[
                        const SizedBox(height: 10),
                        Banner(
                          message: l10n.t('pick-on-map.offline'),
                          tone: BannerTone.warn,
                        ),
                      ],
                      if (_geocodeFailed) ...<Widget>[
                        const SizedBox(height: 10),
                        Banner(
                          message: l10n.t('pick-on-map.geocodeFailed'),
                          tone: BannerTone.error,
                          supporting: l10n.t('pick-on-map.manualEntry'),
                        ),
                      ],
                      const SizedBox(height: 12),
                      PrimaryButton(
                        label: l10n.t('pick-on-map.confirm'),
                        onPressed: canConfirm
                            ? () => Navigator.of(context).pop(resolved)
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PinWithBubble extends StatelessWidget {
  const _PinWithBubble({required this.bubble, required this.pulse});

  final String bubble;
  final bool pulse;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          constraints: const BoxConstraints(maxWidth: 240),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(8),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x330F172A),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            bubble,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Stack(
              alignment: Alignment.topCenter,
              children: <Widget>[
                Opacity(
                  opacity: pulse ? 0.55 : 1,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      width: 11,
                      height: 11,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 24),
                  child: Icon(
                    Icons.location_on_rounded,
                    size: 38,
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
            Container(
              width: 18,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.ink.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
