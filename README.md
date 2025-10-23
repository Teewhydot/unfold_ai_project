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
