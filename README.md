# Unfold AI Project - Biometrics Dashboard

A high-performance, interactive Flutter dashboard for visualizing biometric data from wearable devices and journaling. Features synchronized time-series charts with smooth pan/zoom, intelligent data decimation, and graceful handling of real-world data conditions.

## Features

### 📊 **Three Synchronized Charts**
- HRV (Heart Rate Variability) with 7-day rolling mean ±1σ bands
- RHR (Resting Heart Rate)
- Steps

### 🎯 **Interactive Controls**
- Range Switching: Toggle between 7d / 30d / 90d views
- Journal Annotations: Vertical markers with mood emojis on journal entry dates
- Tap to Explore: View detailed tooltips with date and values
- Large Dataset Toggle: Test performance with 10k+ simulated data points

### ⚡ **Performance Optimizations**
- LTTB Decimation: Largest Triangle Three Buckets algorithm for visual fidelity
- Adaptive Rendering: Automatically decimates datasets >100 points
- Maintains <16ms frame time even with 10,000+ data points
- Efficient caching with 5-minute TTL

### 🎨 **UX**
- Loading States: Smooth shimmer animations
- Error Handling: Graceful retry with user-friendly messages
- Empty States: Clear guidance when no data available
- Dark Mode: Beautiful, modern UI optimized for readability
- Responsive: Tested at 375px width for mobile devices


## Data Handling

### Mock Data
- **90 days** of biometric data in `assets/biometrics_90d.json`
- **8 journal entries** in `assets/journals.json`
- Simulated **700-1200ms latency** on data load
- **~10% random failure rate** to test error states

### Real-World Conditions
✅ Handles missing/incomplete data gracefully  
✅ Filters by date range efficiently  
✅ Manages large datasets with decimation  
✅ Caches results to minimize redundant loads

## Performance Note

### Method: LTTB (Largest Triangle Three Buckets)

The dashboard uses the **LTTB algorithm** for data decimation, which:
- Preserves visual characteristics of the original dataset
- Maintains min/max values for accurate representation
- Reduces render points while keeping trend visibility
- Operates in O(n) time complexity

### Metrics

| Dataset Size | Decimated To | Frame Time | Algorithm |
|--------------|--------------|------------|-----------|
| 90 points    | 90 (no decimation) | <5ms | None |
| 1,000 points | 100 points   | <10ms | LTTB |
| 10,000 points| 200 points   | <16ms | LTTB |

### Optimizations Applied

1. Data Decimation: LTTB algorithm reduces points while preserving visual fidelity
2. Lazy Rendering: Charts only render visible data points
3. Efficient State Management: Minimal rebuilds with targeted setState
4. Caching: 5-minute TTL prevents redundant data loads
5. Gradient Optimization: Uses LinearGradient for smooth area fills
6. Rolling Statistics: Pre-calculated for HRV bands (7-day window)

## Architecture

### Project Structure

```
lib/
├── core/
│   └── theme/              # Centralized theming system
│       ├── app_theme.dart  # Dark theme configuration
│       └── colors.dart     # Color palette constants
├── models/                 # Data models
│   ├── biometric_data.dart # Container for biometrics + journals
│   ├── biometric_entry.dart# Single biometric data point
│   ├── journal_entry.dart  # User journal entry
│   └── metric_type.dart    # Enum for HRV/RHR/Steps
├── screens/
│   └── dashboard_screen.dart # Main UI screen
├── services/               # Business logic layer
│   ├── biometric_service.dart # Data fetching + caching
│   ├── data_cache.dart    # In-memory cache (5min TTL)
│   └── data_service.dart  # Mock API with simulated latency
├── utils/                  # Pure functions
│   ├── data_decimator.dart # LTTB algorithm implementation
│   └── date_formatter.dart # Date utilities
└── widgets/                # Reusable UI components
    ├── error_widget.dart   # Error state with retry
    ├── loading_shimmer.dart# Skeleton loading state
    ├── metric_card.dart    # Summary statistic cards
    ├── range_selector.dart # 7d/30d/90d toggle buttons
    ├── synchronized_charts.dart # Main chart widget
    └── time_series_chart.dart   # (deprecated in favor of synchronized_charts)
```

### Component Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                      Presentation Layer                      │
│  ┌──────────────────┐      ┌──────────────────────────┐    │
│  │ DashboardScreen  │──────│  SynchronizedCharts      │    │
│  │                  │      │  - 3 synced LineCharts   │    │
│  │ - MetricCards    │      │  - Pan/Zoom gestures     │    │
│  │ - RangeSelector  │      │  - Touch indicators      │    │
│  │ - Error/Loading  │      │  - Journal annotations   │    │
│  └──────────────────┘      └──────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                     Business Logic Layer                     │
│  ┌──────────────────┐      ┌──────────────────────────┐    │
│  │BiometricService  │──────│     DataCache            │    │
│  │                  │      │  - In-memory storage     │    │
│  │ - fetchData()    │      │  - TTL: 5 minutes        │    │
│  │ - Error handling │      │  - Key: date range       │    │
│  │ - Retry logic    │      └──────────────────────────┘    │
│  └──────────────────┘                                       │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                        Data Layer                            │
│  ┌──────────────────┐      ┌──────────────────────────┐    │
│  │  DataService     │      │   DataDecimator          │    │
│  │                  │      │                          │    │
│  │ - Mock API       │      │  - LTTB algorithm        │    │
│  │ - JSON assets    │      │  - Rolling statistics    │    │
│  │ - 700-1200ms lag │      │  - Min/max preservation  │    │
│  │ - 10% fail rate  │      └──────────────────────────┘    │
│  └──────────────────┘                                       │
└─────────────────────────────────────────────────────────────┘
```

### Key Components & Responsibilities

#### **1. DashboardScreen** (`lib/screens/dashboard_screen.dart`)
**Role**: Main orchestrator and UI container

- Manages app-level state (date range, loading, errors)
- Coordinates between BiometricService and child widgets
- Handles range switching (7d/30d/90d)
- Displays metric summary cards (avg HRV, RHR, steps)
- Provides refresh functionality

**Key Methods**:
- `_loadData()` - Fetches and filters biometric data
- `_handleRangeChange()` - Updates date range and reloads
- `_calculateStats()` - Computes summary metrics

#### **2. SynchronizedCharts** (`lib/widgets/synchronized_charts.dart`)
**Role**: Interactive chart visualization with gesture support

- Renders 3 synchronized LineCharts (HRV, RHR, Steps)
- Implements native pan/zoom with `FlTransformationConfig`
- Shared `TransformationController` across all 3 charts
- Manual zoom buttons (1x/2x/4x) synced with gesture zoom
- Crosshair tooltips with journal data integration
- Long-press to view journal details in modal

**Key Features**:
- Touch synchronization via shared `touchedIndex` state
- Data decimation via `DataDecimator.decimateLTTB()`
- Rolling mean/std dev bands for HRV chart
- Vertical markers for journal entries with mood emojis

#### **3. BiometricService** (`lib/services/biometric_service.dart`)
**Role**: Data fetching abstraction with caching

- Wraps `DataService` with cache layer
- Returns `BiometricData` (biometrics + journals)
- Filters data by date range
- Handles errors and retries
- Cache TTL: 5 minutes

**API**:
```dart
Future<BiometricData> fetchBiometricData({
  required DateTime startDate,
  required DateTime endDate,
}) async
```

#### **4. DataDecimator** (`lib/utils/data_decimator.dart`)
**Role**: High-performance data reduction

**LTTB Algorithm** (Largest Triangle Three Buckets):
- Input: List of FlSpot (x, y coordinates)
- Output: Decimated list preserving visual characteristics
- Time Complexity: O(n)
- Guarantees: Preserves min/max, maintains trend visibility

**Additional Functions**:
- `calculateRollingMean()` - 7-day moving average for HRV
- `calculateRollingStdDev()` - Standard deviation bands
- `getMinMax()` - Efficient min/max extraction

### Data Flow

```
┌──────────────┐
│   User Tap   │  Select "30d" range
└──────┬───────┘
       ↓
┌──────────────────────────────────────────────┐
│          DashboardScreen.setState()          │
│  - Updates _selectedRange                    │
│  - Calculates startDate/endDate              │
│  - Calls _loadData()                         │
└──────┬───────────────────────────────────────┘
       ↓
┌──────────────────────────────────────────────┐
│      BiometricService.fetchBiometricData()   │
│  - Checks DataCache for existing data        │
│  - Cache miss → calls DataService            │
│  - Cache hit → returns cached BiometricData  │
└──────┬───────────────────────────────────────┘
       ↓
┌──────────────────────────────────────────────┐
│       DataService.loadBiometricData()        │
│  - Loads JSON from assets/                   │
│  - Simulates 700-1200ms latency              │
│  - 10% chance of throwing error              │
│  - Returns BiometricData                     │
└──────┬───────────────────────────────────────┘
       ↓
┌──────────────────────────────────────────────┐
│         Filter by Date Range                 │
│  - biometrics.where((e) => e.date >= start)  │
│  - Map journal entries to dates              │
└──────┬───────────────────────────────────────┘
       ↓
┌──────────────────────────────────────────────┐
│        DashboardScreen.build()               │
│  - Pass filtered data to SynchronizedCharts  │
│  - Display MetricCards with stats            │
└──────┬───────────────────────────────────────┘
       ↓
┌──────────────────────────────────────────────┐
│     SynchronizedCharts.buildChart()          │
│  - Convert BiometricEntry → FlSpot           │
│  - Apply LTTB decimation (if > 100 points)   │
│  - Calculate rolling statistics (HRV only)   │
│  - Render 3 LineCharts with fl_chart         │
└──────────────────────────────────────────────┘
```

### State Management

**Approach**: `StatefulWidget` with `setState()`

**Rationale**:
- Simple, predictable state updates
- No external dependencies (Provider, BLoC, Riverpod)
- Appropriate for single-screen app
- Easy to understand and maintain

**State Locations**:
1. **DashboardScreen**:
   - `_selectedRange` - Current date range (7d/30d/90d)
   - `_isLoading` - Loading state
   - `_error` - Error message (if any)
   - `_biometricData` - Fetched data
   - `_showLargeDataset` - Test mode toggle

2. **SynchronizedCharts**:
   - `touchedIndex` - Currently touched data point
   - `_transformationController` - Pan/zoom state
   - `_zoomLevel` - Manual zoom level (1x/2x/4x)

**Cache Layer**: `DataCache` (singleton)
- In-memory Map<String, CachedData>
- TTL: 5 minutes per entry
- Key format: "startDate-endDate"

### Recent Enhancements

#### **1. Native Pan/Zoom Gestures** ✅
- **Before**: Custom `SingleChildScrollView` with manual zoom buttons
- **After**: fl_chart's `FlTransformationConfig` with native gestures
- **Benefits**:
  - Pinch-to-zoom on mobile
  - Smooth pan gestures
  - Synced across all 3 charts
  - Bidirectional sync with manual zoom buttons

**Implementation** (lib/widgets/synchronized_charts.dart:624-629):
```dart
transformationConfig: FlTransformationConfig(
  scaleAxis: FlScaleAxis.horizontal,
  minScale: 1.0,
  maxScale: 4.0,
  transformationController: _transformationController,
),
```

#### **2. Netlify Deployment Support** ✅
- **Files Added**:
  - `netlify.toml` - Build configuration
  - `web/_redirects` - SPA routing rules
  - `deploy.sh` / `deploy.bat` - Build scripts
  - `DEPLOYMENT.md` - Deployment guide
  - `TROUBLESHOOTING.md` - Debug guide

- **Fixes Applied**:
  - Disabled service worker (`--pwa-strategy=none`)
  - Added loading indicator to index.html
  - Error handling with 30s timeout
  - CORS headers for CanvasKit

#### **3. Enhanced Error Handling** ✅
- **web/index.html**: JavaScript error catching
- **Timeout detection**: Shows error if app doesn't load in 30s
- **User-friendly messages**: "Retry" button on failures
- **Console logging**: All errors logged for debugging

### Technology Stack

| Category | Technology | Version | Purpose |
|----------|-----------|---------|---------|
| **Framework** | Flutter | 3.32.2 | Cross-platform UI |
| **Language** | Dart | 3.8.1 | Programming language |
| **Charts** | fl_chart | 0.70.2 | Time-series visualization |
| **State** | Provider | 6.1.1 | (Not currently used) |
| **HTTP** | http | 1.1.0 | (For future API calls) |
| **Formatting** | intl | 0.19.0 | Date/number formatting |
| **Collections** | collection | 1.18.0 | List utilities |

**Why These Choices**:
- **fl_chart**: Best Flutter charting library for time-series
- **No state management lib**: setState() sufficient for demo
- **Mock data**: Demonstrates real-world handling without backend
- **Dark theme**: Reduces eye strain for data-heavy UIs

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd unfold_ai_project

# Install dependencies
flutter pub get

# Run the app
flutter run
```

### Running Tests

```bash
# Run all tests
flutter test

# Run specific test suites
flutter test test/utils/data_decimator_test.dart
flutter test test/widgets/synchronized_charts_test.dart

# Run with coverage
flutter test --coverage
```

## Test Coverage

### Unit Tests (`test/utils/data_decimator_test.dart`)
✅ LTTB preserves min/max values  
✅ LTTB produces correct output size  
✅ Bucket averaging calculates correct averages  
✅ Rolling mean/std dev calculations  
✅ Performance with 10k+ points (<100ms)

### Widget Tests (`test/widgets/synchronized_charts_test.dart`)
✅ Empty state display  
✅ Chart rendering with data  
✅ 90d → 7d range switching updates x-axis  
✅ Decimation for large datasets  
✅ Journal annotations display  
✅ Graceful handling of sparse data

### Design Decisions

1. LTTB over Simple Downsampling: Preserves visual peaks/valleys
2. Shared State for Synchronization: Single touch index across all charts
3. Shimmer Loading: Better UX than spinners for skeleton states
4. Dark Theme: Reduces eye strain for data-heavy dashboards
5. Vertical Journal Markers: Non-intrusive annotations with emoji labels

### Trade-offs

- Memory vs Speed: Caching trades memory for faster subsequent loads
- Decimation Threshold: 100 points balances detail vs performance
- Simulated Latency: Realistic testing but slower initial load
