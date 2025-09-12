// research_dashboard/src/components/maps/LiveTripsMap.tsx
import React, { useEffect, useState } from 'react';
import { MapContainer, TileLayer, Marker, Popup, Polyline } from 'react-leaflet';
import { LatLngExpression } from 'leaflet';
import 'leaflet/dist/leaflet.css';

// Fix for default markers in react-leaflet
import L from 'leaflet';
import icon from 'leaflet/dist/images/marker-icon.png';
import iconShadow from 'leaflet/dist/images/marker-shadow.png';

let DefaultIcon = L.divIcon({
  html: `<div style="background-color: #2196F3; width: 20px; height: 20px; border-radius: 50%; border: 2px solid white;"></div>`,
  iconSize: [20, 20],
  className: 'custom-div-icon'
});

L.Marker.prototype.options.icon = DefaultIcon;

interface Trip {
  id: string;
  user_id: string;
  start_location: [number, number];
  end_location?: [number, number];
  current_location?: [number, number];
  mode: string;
  status: 'active' | 'completed' | 'paused';
  started_at: string;
  route_points?: [number, number][];
}

interface LiveTripsMapProps {
  height?: string;
  showActiveOnly?: boolean;
}

const LiveTripsMap: React.FC<LiveTripsMapProps> = ({ 
  height = '400px', 
  showActiveOnly = true 
}) => {
  const [trips, setTrips] = useState<Trip[]>([]);
  const [loading, setLoading] = useState(true);

  // Kerala center coordinates
  const keralaCenter: LatLngExpression = [10.8505, 76.2711];

  useEffect(() => {
    // Mock data for demonstration
    const mockTrips: Trip[] = [
      {
        id: '1',
        user_id: 'user1',
        start_location: [10.8505, 76.2711], // Kochi
        current_location: [10.8505, 76.2711],
        mode: 'bus',
        status: 'active',
        started_at: new Date().toISOString(),
        route_points: [
          [10.8505, 76.2711],
          [10.8520, 76.2720],
          [10.8530, 76.2730]
        ]
      },
      {
        id: '2',
        user_id: 'user2',
        start_location: [9.9312, 76.2673], // Kochi Airport area
        current_location: [9.9320, 76.2680],
        mode: 'car',
        status: 'active',
        started_at: new Date(Date.now() - 300000).toISOString(), // 5 minutes ago
        route_points: [
          [9.9312, 76.2673],
          [9.9315, 76.2675],
          [9.9320, 76.2680]
        ]
      },
      {
        id: '3',
        user_id: 'user3',
        start_location: [11.2588, 75.7804], // Kozhikode
        end_location: [11.2500, 75.7700],
        mode: 'train',
        status: 'completed',
        started_at: new Date(Date.now() - 1800000).toISOString(), // 30 minutes ago
        route_points: [
          [11.2588, 75.7804],
          [11.2550, 75.7750],
          [11.2500, 75.7700]
        ]
      }
    ];

    setTrips(showActiveOnly ? mockTrips.filter(t => t.status === 'active') : mockTrips);
    setLoading(false);
  }, [showActiveOnly]);

  const getModeColor = (mode: string): string => {
    const colors: { [key: string]: string } = {
      'bus': '#FF5722',
      'car': '#2196F3',
      'train': '#4CAF50',
      'metro': '#9C27B0',
      'bike': '#FF9800',
      'walk': '#795548',
      'auto': '#FFEB3B'
    };
    return colors[mode] || '#9E9E9E';
  };

  const getStatusColor = (status: string): string => {
    const colors: { [key: string]: string } = {
      'active': '#4CAF50',
      'completed': '#2196F3',
      'paused': '#FF9800'
    };
    return colors[status] || '#9E9E9E';
  };

  if (loading) {
    return (
      <div style={{ height, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        Loading map...
      </div>
    );
  }

  return (
    <div style={{ height, width: '100%' }}>
      <MapContainer
        center={keralaCenter}
        zoom={8}
        style={{ height: '100%', width: '100%' }}
      >
        <TileLayer
          attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
          url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
        />
        
        {trips.map((trip) => (
          <React.Fragment key={trip.id}>
            {/* Route polyline */}
            {trip.route_points && trip.route_points.length > 1 && (
              <Polyline
                positions={trip.route_points}
                color={getModeColor(trip.mode)}
                weight={4}
                opacity={0.7}
              />
            )}
            
            {/* Current/End location marker */}
            <Marker 
              position={trip.current_location || trip.end_location || trip.start_location}
              icon={L.divIcon({
                html: `<div style="background-color: ${getStatusColor(trip.status)}; width: 16px; height: 16px; border-radius: 50%; border: 2px solid white; box-shadow: 0 2px 4px rgba(0,0,0,0.3);"></div>`,
                iconSize: [16, 16],
                className: 'custom-trip-marker'
              })}
            >
              <Popup>
                <div>
                  <strong>Trip {trip.id}</strong><br />
                  Mode: {trip.mode}<br />
                  Status: {trip.status}<br />
                  Started: {new Date(trip.started_at).toLocaleTimeString()}
                </div>
              </Popup>
            </Marker>
          </React.Fragment>
        ))}
      </MapContainer>
    </div>
  );
};

export default LiveTripsMap;
