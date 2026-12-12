import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/language.dart';
import 'ride_repository.dart';

/// Centre of Kigali, where the map starts when nothing is chosen yet.
const kigaliCentre = GeoPoint(-1.9441, 30.0619);

/// Opens the map and returns the chosen point (null if the driver goes back).
/// A provider so widget tests can replace the real map.
typedef PlacePicker = Future<GeoPoint?> Function(BuildContext context, {required String title, GeoPoint? start});

final placePickerProvider = Provider<PlacePicker>((ref) => _openMap);

Future<GeoPoint?> _openMap(BuildContext context, {required String title, GeoPoint? start}) async {
  final route = MaterialPageRoute<GeoPoint>(
    builder: (_) => MapPickerScreen(title: title, start: start ?? kigaliCentre),
  );
  final point = await Navigator.of(context).push(route);
  // Return only when the closing animation is over: Flutter then gives focus back to the
  // form's last text field, and the caller can close the keyboard after that.
  final animation = route.animation;
  if (animation != null && animation.status != AnimationStatus.dismissed) {
    final done = Completer<void>();
    void listener(AnimationStatus status) {
      if (status == AnimationStatus.dismissed && !done.isCompleted) done.complete();
    }
    animation.addStatusListener(listener);
    await done.future.timeout(const Duration(seconds: 1), onTimeout: () {});
    animation.removeStatusListener(listener);
  }
  return point;
}

/// Full-screen map with a fixed pin in the middle: move the map until the pin
/// is on the place, then press "Use this place".
class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key, required this.title, required this.start});

  final String title;
  final GeoPoint start;

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  late LatLng _centre = LatLng(widget.start.lat, widget.start.lng);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(target: _centre, zoom: 15),
            onCameraMove: (position) => _centre = position.target,
            myLocationButtonEnabled: false,
            mapToolbarEnabled: false,
            zoomControlsEnabled: false,
          ),
          // The pin's point is at the centre of the map.
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 48),
                child: Icon(Icons.location_on, size: 48, color: theme.colorScheme.error),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 24,
            child: SafeArea(
              child: FilledButton(
                key: const Key('use-this-place'),
                onPressed: () => Navigator.of(context).pop(GeoPoint(_centre.latitude, _centre.longitude)),
                child: Text(context.l10n.useThisPlace),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
