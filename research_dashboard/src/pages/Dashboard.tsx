// research_dashboard/src/pages/Dashboard.tsx
import React, { useState, useEffect } from 'react';
import {
  Grid,
  Card,
  CardContent,
  Typography,
  Box,
  CircularProgress,
  Alert,
  Tabs,
  Tab,
  Paper,
  Button,
  FormControl,
  InputLabel,
  Select,
  MenuItem,
  SelectChangeEvent
} from '@mui/material';
import {
  LineChart,
  Line,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  Legend,
  PieChart,
  Pie,
  Cell,
  BarChart,
  Bar,
  ResponsiveContainer
} from 'recharts';

import { useApi } from '../hooks/useApi';
import LiveTripsMap from '../components/maps/LiveTripsMap';
import { formatNumber, formatCurrency } from '../utils/formatters';

interface DashboardOverview {
  total_users: number;
  active_users: number;
  total_trips: number;
  total_food_entries: number;
  data_quality: {
    avg_quality_score: number;
    high_quality_percentage: number;
  };
  user_engagement: {
    active_user_percentage: number;
  };
}

interface ModeSplit {
  mode: string;
  count: number;
  percentage: number;
  avg_distance_km: number;
  avg_cost: number;
}

interface TemporalPattern {
  time_period: any;
  trip_count: number;
  unique_users: number;
  most_common_mode: string;
}

const COLORS = ['#0088FE', '#00C49F', '#FFBB28', '#FF8042', '#8884D8', '#82ca9d'];

interface DashboardProps {
  onLogout?: () => void;
}

export default function Dashboard({ onLogout }: DashboardProps) {
  const [tabValue, setTabValue] = useState(0);
  const [timeFilter, setTimeFilter] = useState(30);
  const [overview, setOverview] = useState<DashboardOverview | null>(null);
  const [modeSplit, setModeSplit] = useState<ModeSplit[]>([]);
  const [temporalPatterns, setTemporalPatterns] = useState<TemporalPattern[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const { get } = useApi();

  useEffect(() => {
    loadDashboardData();
  }, [timeFilter]);

  const loadDashboardData = async () => {
    try {
      setLoading(true);
      setError(null);

      // Try to load data from API, fallback to mock data if API is not available
      try {
        const [overviewRes, modeSplitRes, temporalRes] = await Promise.all([
          get(`/analytics/dashboard/overview?days=${timeFilter}`),
          get(`/analytics/trips/mode-split?days=${timeFilter}`),
          get(`/analytics/trips/temporal-patterns?days=${timeFilter}&granularity=hour`)
        ]);

        setOverview(overviewRes.data as DashboardOverview);
        setModeSplit((modeSplitRes.data as any)?.mode_split || []);
        setTemporalPatterns((temporalRes.data as any)?.temporal_patterns || []);
      } catch (apiError) {
        // Fallback to mock data if API is not available
        console.log('API not available, using mock data');
        
        // Mock overview data
        const mockOverview: DashboardOverview = {
          total_users: 2547,
          active_users: 892,
          total_trips: 15678,
          total_food_entries: 8943,
          data_quality: {
            avg_quality_score: 0.87,
            high_quality_percentage: 73.5
          },
          user_engagement: {
            active_user_percentage: 35.0
          }
        };

        // Mock mode split data
        const mockModeSplit: ModeSplit[] = [
          { mode: 'Bus', count: 5234, percentage: 33.4, avg_distance_km: 12.5, avg_cost: 45 },
          { mode: 'Car', count: 3567, percentage: 22.7, avg_distance_km: 18.2, avg_cost: 120 },
          { mode: 'Auto', count: 2890, percentage: 18.4, avg_distance_km: 8.7, avg_cost: 85 },
          { mode: 'Walk', count: 2345, percentage: 15.0, avg_distance_km: 2.1, avg_cost: 0 },
          { mode: 'Bike', count: 1234, percentage: 7.9, avg_distance_km: 5.3, avg_cost: 15 },
          { mode: 'Train', count: 408, percentage: 2.6, avg_distance_km: 25.6, avg_cost: 35 }
        ];

        // Mock temporal patterns data
        const mockTemporalPatterns: TemporalPattern[] = Array.from({ length: 24 }, (_, hour) => ({
          time_period: { hour },
          trip_count: Math.floor(Math.random() * 500) + 100,
          unique_users: Math.floor(Math.random() * 200) + 50,
          most_common_mode: ['Bus', 'Car', 'Auto', 'Walk'][Math.floor(Math.random() * 4)]
        }));

        setOverview(mockOverview);
        setModeSplit(mockModeSplit);
        setTemporalPatterns(mockTemporalPatterns);
      }

    } catch (err: any) {
      setError(err.message || 'Failed to load dashboard data');
    } finally {
      setLoading(false);
    }
  };

  const handleTimeFilterChange = (event: SelectChangeEvent<number>) => {
    setTimeFilter(event.target.value as number);
  };

  const handleTabChange = (event: React.SyntheticEvent, newValue: number) => {
    setTabValue(newValue);
  };

  if (loading) {
    return (
      <Box display="flex" justifyContent="center" alignItems="center" minHeight="400px">
        <CircularProgress size={60} />
      </Box>
    );
  }

  if (error) {
    return (
      <Alert severity="error" sx={{ margin: 2 }}>
        {error}
        <Button onClick={loadDashboardData} sx={{ ml: 2 }}>
          Retry
        </Button>
      </Alert>
    );
  }

  return (
    <Box sx={{ p: 3 }}>
      {/* Header */}
      <Box display="flex" justifyContent="space-between" alignItems="center" mb={3}>
        <Typography variant="h4" component="h1" fontWeight="bold">
          NATPAC Research Dashboard
        </Typography>
        <Box display="flex" alignItems="center" gap={2}>
          <FormControl size="small" sx={{ minWidth: 120 }}>
            <InputLabel>Time Period</InputLabel>
            <Select
              value={timeFilter}
              label="Time Period"
              onChange={handleTimeFilterChange}
            >
              <MenuItem value={7}>Last 7 days</MenuItem>
              <MenuItem value={30}>Last 30 days</MenuItem>
              <MenuItem value={90}>Last 90 days</MenuItem>
              <MenuItem value={365}>Last year</MenuItem>
            </Select>
          </FormControl>
          {onLogout && (
            <Button
              variant="outlined"
              color="secondary"
              onClick={onLogout}
              size="small"
            >
              Logout
            </Button>
          )}
        </Box>
      </Box>

      {/* Overview Cards */}
      {overview && (
        <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 3, mb: 3 }}>
          <Box sx={{ flex: '1 1 250px', minWidth: '250px' }}>
            <Card>
              <CardContent>
                <Typography color="textSecondary" gutterBottom>
                  Total Users
                </Typography>
                <Typography variant="h4" component="div">
                  {formatNumber(overview.total_users)}
                </Typography>
                <Typography variant="body2" color="text.secondary">
                  {overview.user_engagement.active_user_percentage}% active
                </Typography>
              </CardContent>
            </Card>
          </Box>
          
          <Box sx={{ flex: '1 1 250px', minWidth: '250px' }}>
            <Card>
              <CardContent>
                <Typography color="textSecondary" gutterBottom>
                  Total Trips
                </Typography>
                <Typography variant="h4" component="div">
                  {formatNumber(overview.total_trips)}
                </Typography>
                <Typography variant="body2" color="text.secondary">
                  Last {timeFilter} days
                </Typography>
              </CardContent>
            </Card>
          </Box>

          <Box sx={{ flex: '1 1 250px', minWidth: '250px' }}>
            <Card>
              <CardContent>
                <Typography color="textSecondary" gutterBottom>
                  Food Entries
                </Typography>
                <Typography variant="h4" component="div">
                  {formatNumber(overview.total_food_entries)}
                </Typography>
                <Typography variant="body2" color="text.secondary">
                  Cultural data points
                </Typography>
              </CardContent>
            </Card>
          </Box>

          <Box sx={{ flex: '1 1 250px', minWidth: '250px' }}>
            <Card>
              <CardContent>
                <Typography color="textSecondary" gutterBottom>
                  Data Quality
                </Typography>
                <Typography variant="h4" component="div">
                  {(overview.data_quality.avg_quality_score * 100).toFixed(0)}%
                </Typography>
                <Typography variant="body2" color="text.secondary">
                  {overview.data_quality.high_quality_percentage}% high quality
                </Typography>
              </CardContent>
            </Card>
          </Box>
        </Box>
      )}

      {/* Tabs for different views */}
      <Paper sx={{ mb: 3 }}>
        <Tabs value={tabValue} onChange={handleTabChange} variant="fullWidth">
          <Tab label="Transport Analysis" />
          <Tab label="Live Tracking" />
          <Tab label="Food Analytics" />
          <Tab label="User Engagement" />
        </Tabs>
      </Paper>

      {/* Tab Content */}
      {tabValue === 0 && (
        <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 3 }}>
          {/* Mode Split Chart */}
          <Box sx={{ flex: '1 1 45%', minWidth: '400px' }}>
            <Card>
              <CardContent>
                <Typography variant="h6" gutterBottom>
                  Transport Mode Distribution
                </Typography>
                <ResponsiveContainer width="100%" height={300}>
                  <PieChart>
                    <Pie
                      data={modeSplit}
                      cx="50%"
                      cy="50%"
                      labelLine={false}
                      label={(entry: any) => `${entry.mode} (${entry.percentage}%)`}
                      outerRadius={80}
                      fill="#8884d8"
                      dataKey="count"
                    >
                      {modeSplit.map((entry, index) => (
                        <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
                      ))}
                    </Pie>
                    <Tooltip />
                  </PieChart>
                </ResponsiveContainer>
              </CardContent>
            </Card>
          </Box>

          {/* Hourly Patterns */}
          <Box sx={{ flex: '1 1 45%', minWidth: '400px' }}>
            <Card>
              <CardContent>
                <Typography variant="h6" gutterBottom>
                  Hourly Trip Patterns
                </Typography>
                <ResponsiveContainer width="100%" height={300}>
                  <BarChart data={temporalPatterns}>
                    <CartesianGrid strokeDasharray="3 3" />
                    <XAxis 
                      dataKey="time_period.hour" 
                      tickFormatter={(hour) => `${hour}:00`}
                    />
                    <YAxis />
                    <Tooltip 
                      labelFormatter={(hour) => `${hour}:00 - ${hour + 1}:00`}
                    />
                    <Bar dataKey="trip_count" fill="#2E7D32" />
                  </BarChart>
                </ResponsiveContainer>
              </CardContent>
            </Card>
          </Box>

          {/* Mode Statistics Table */}
          <Box sx={{ flex: '1 1 100%', width: '100%' }}>
            <Card>
              <CardContent>
                <Typography variant="h6" gutterBottom>
                  Detailed Transport Mode Statistics
                </Typography>
                <Box sx={{ overflowX: 'auto' }}>
                  <table style={{ width: '100%', borderCollapse: 'collapse' }}>
                    <thead>
                      <tr style={{ backgroundColor: '#f5f5f5' }}>
                        <th style={{ padding: '12px', textAlign: 'left', borderBottom: '1px solid #ddd' }}>
                          Mode
                        </th>
                        <th style={{ padding: '12px', textAlign: 'right', borderBottom: '1px solid #ddd' }}>
                          Trip Count
                        </th>
                        <th style={{ padding: '12px', textAlign: 'right', borderBottom: '1px solid #ddd' }}>
                          Percentage
                        </th>
                        <th style={{ padding: '12px', textAlign: 'right', borderBottom: '1px solid #ddd' }}>
                          Avg Distance (km)
                        </th>
                        <th style={{ padding: '12px', textAlign: 'right', borderBottom: '1px solid #ddd' }}>
                          Avg Cost (₹)
                        </th>
                      </tr>
                    </thead>
                    <tbody>
                      {modeSplit.map((mode, index) => (
                        <tr key={index} style={{ borderBottom: '1px solid #eee' }}>
                          <td style={{ padding: '12px', textTransform: 'capitalize' }}>
                            {mode.mode.replace('_', ' ')}
                          </td>
                          <td style={{ padding: '12px', textAlign: 'right' }}>
                            {formatNumber(mode.count)}
                          </td>
                          <td style={{ padding: '12px', textAlign: 'right' }}>
                            {mode.percentage}%
                          </td>
                          <td style={{ padding: '12px', textAlign: 'right' }}>
                            {mode.avg_distance_km.toFixed(1)}
                          </td>
                          <td style={{ padding: '12px', textAlign: 'right' }}>
                            {formatCurrency(mode.avg_cost)}
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </Box>
              </CardContent>
            </Card>
          </Box>
        </Box>
      )}

      {tabValue === 1 && (
        <Box sx={{ width: '100%' }}>
          <Box sx={{ width: '100%' }}>
            <Card>
              <CardContent>
                <Typography variant="h6" gutterBottom>
                  Real-time Trip Tracking
                </Typography>
                <Box sx={{ height: 500 }}>
                  <LiveTripsMap />
                </Box>
              </CardContent>
            </Card>
          </Box>
        </Box>
      )}

      {tabValue === 2 && (
        <Box sx={{ width: '100%' }}>
          <Box sx={{ width: '100%' }}>
            <Card>
              <CardContent>
                <Typography variant="h6" gutterBottom>
                  Food Consumption Analytics
                </Typography>
                <Typography variant="body1" color="text.secondary">
                  Food analytics dashboard coming soon...
                </Typography>
                {/* Food analytics components would go here */}
              </CardContent>
            </Card>
          </Box>
        </Box>
      )}

      {tabValue === 3 && (
        <Box sx={{ width: '100%' }}>
          <Box sx={{ width: '100%' }}>
            <Card>
              <CardContent>
                <Typography variant="h6" gutterBottom>
                  User Engagement Metrics
                </Typography>
                <Typography variant="body1" color="text.secondary">
                  User engagement analytics coming soon...
                </Typography>
                {/* User engagement components would go here */}
              </CardContent>
            </Card>
          </Box>
        </Box>
      )}
    </Box>
  );
}