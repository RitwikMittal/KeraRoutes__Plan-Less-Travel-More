// mobile_app/lib/features/trip_tracking/widgets/trip_map.dart
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class TripMap extends StatelessWidget {
  final Position? currentPosition;
  final List<Position>? routePoints;
  final bool isActive;

  const TripMap({
    Key? key,
    this.currentPosition,
    this.routePoints,
    this.isActive = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            // Map placeholder (you can integrate with actual map widget)
            Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.blue.shade50,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.map,
                      size: 48,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Map View',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '(Integration with actual map service)',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            //// Status overlay
            if (currentPosition != null)
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lat: ${currentPosition!.latitude.toStringAsFixed(4)}',
                        style: const TextStyle(fontSize: 10),
                      ),
                      Text(
                        'Lng: ${currentPosition!.longitude.toStringAsFixed(4)}',
                        style: const TextStyle(fontSize: 10),
                      ),
                      if (routePoints != null)
                        Text(
                          'Points: ${routePoints!.length}',
                          style: const TextStyle(fontSize: 10),
                        ),
                    ],
                  ),
                ),
              ),
            
            // Active indicator
            if (isActive)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.radio_button_checked, color: Colors.white, size: 12),
                      SizedBox(width: 4),
                      Text('TRACKING', style: TextStyle(color: Colors.white, fontSize: 10)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}