# SkyCast - Weather Pattern Prediction System

## Overview

SkyCast is an advanced meteorological prediction system built on the Stacks blockchain. It manages multiple weather patterns, tracks forecaster performance, maintains regional data, and provides confidence-based weather forecasting.

## Core Concept

The system operates using "patterns" - weather models that apply different algorithms to temperature and pressure inputs to generate forecasts. Each pattern has unique characteristics, accuracy ratings, and reliability metrics suited for different atmospheric conditions.

## Features

###  Multiple Weather Patterns
- Three pre-configured meteorological models
- Pattern-specific accuracy and reliability tracking
- Usage statistics and performance metrics
- Historical accuracy records

### 👨‍🔬 Forecaster Management
- Designated chief forecaster controls operations
- Experience level tracking
- Pattern switching authority
- System operational controls

### 📊 Comprehensive Statistics
- Individual forecaster performance metrics
- Confidence level calculations
- Regional forecast tracking
- Historical data storage

### 🗺️ Regional Support
- Multi-region forecast capability
- Regional pattern usage tracking
- Location-specific data collection

### 🎯 Confidence System
- Dynamic confidence calculation
- Configurable confidence thresholds
- Quality control mechanisms

## Weather Patterns

### 1. Sun-Stable (ID: 1)
**Description**: Clear predictable conditions with minimal variation

- **Formula**: h + m (linear addition)
- **Accuracy**: 85/100
- **Reliability**: 90/100
- **Best For**: Clear weather, anticyclonic systems, summer conditions
- **Characteristics**: Highly predictable, low variability, stable outputs
- **Confidence**: High (85-95%)
- **Use Cases**: Aviation planning, outdoor events, agriculture

### 2. Storm-Chaos (ID: 2)
**Description**: Wild turbulent systems with rapid changes

- **Formula**: h × m² (exponential pressure influence)
- **Accuracy**: 60/100
- **Reliability**: 50/100
- **Best For**: Severe weather, tropical systems, rapid changes
- **Characteristics**: High variability, extreme conditions, unpredictable
- **Confidence**: Low to Moderate (40-60%)
- **Use Cases**: Storm tracking, emergency management, warnings

### 3. Rain-Cycle (ID: 3)
**Description**: Rhythmic precipitation loops with seasonal patterns

- **Formula**: 2h + m/2 (temperature-weighted cyclic)
- **Accuracy**: 75/100
- **Reliability**: 70/100
- **Best For**: Monsoons, seasonal rains, cyclical patterns
- **Characteristics**: Moderate predictability, seasonal trends
- **Confidence**: Moderate (65-75%)
- **Use Cases**: Seasonal planning, water management, crop cycles

## Smart Contract Functions

### Read-Only Functions

#### `which-live()`
Returns currently active pattern ID.
```clarity
(contract-call? .sky-cast which-live)
;; Returns: uint
```

#### `peek-pattern(uint)`
Get detailed pattern information.
```clarity
(contract-call? .sky-cast peek-pattern u1)
;; Returns: (optional { tag, desc, running, set, casts, accuracy, reliability })
```

#### `all-patterns()`
List all weather patterns.
```clarity
(contract-call? .sky-cast all-patterns)
;; Returns: (list of pattern data)
```

#### `peek-cast(uint)`
Retrieve specific forecast details.
```clarity
(contract-call? .sky-cast peek-cast u1)
;; Returns: (optional { pattern-id, caster, tick, result, temp, pressure, confidence, conditions })
```

#### `total-casts()`
Get total forecasts made.
```clarity
(contract-call? .sky-cast total-casts)
;; Returns: uint
```

#### `who-casts()`
Returns chief forecaster principal.
```clarity
(contract-call? .sky-cast who-casts)
;; Returns: principal
```

#### `is-offline()`
Check system status.
```clarity
(contract-call? .sky-cast is-offline)
;; Returns: bool
```

#### `get-pattern-count()`
Total patterns registered.
```clarity
(contract-call? .sky-cast get-pattern-count)
;; Returns: uint
```

#### `get-accuracy()`
Get global accuracy score.
```clarity
(contract-call? .sky-cast get-accuracy)
;; Returns: uint (0-100)
```

#### `get-experience()`
Get forecaster experience level.
```clarity
(contract-call? .sky-cast get-experience)
;; Returns: uint
```

#### `get-caster-stats(principal)`
View forecaster statistics.
```clarity
(contract-call? .sky-cast get-caster-stats 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
;; Returns: (optional { total-casts, best-result, avg-confidence, last-cast, preferred-pattern })
```

#### `get-pattern-accuracy(uint)`
Get accuracy history for pattern.
```clarity
(contract-call? .sky-cast get-pattern-accuracy u1)
;; Returns: (list of accuracy scores)
```

#### `get-regional-count(uint, uint)`
Get regional forecast count.
```clarity
(contract-call? .sky-cast get-regional-count u5 u1)
;; Returns: uint
```

#### `get-historical(uint)`
Get historical weather data for day.
```clarity
(contract-call? .sky-cast get-historical u100)
;; Returns: (optional { avg-temp, avg-pressure, cast-count })
```

#### `get-max-temp()`
Maximum temperature value.
```clarity
(contract-call? .sky-cast get-max-temp)
;; Returns: uint
```

#### `get-max-pressure()`
Maximum pressure value.
```clarity
(contract-call? .sky-cast get-max-pressure)
;; Returns: uint
```

#### `get-threshold()`
Get confidence threshold.
```clarity
(contract-call? .sky-cast get-threshold)
;; Returns: uint
```

### State-Changing Functions (Forecaster Only)

#### `swap(uint)`
Switch to different weather pattern.
```clarity
(contract-call? .sky-cast swap u2)
;; Returns: (ok uint) or error
;; Errors: ERR-NO-ACCESS, ERR-OFFLINE, ERR-MISSING, ERR-ALREADY
```

#### `add-pattern(uint, string-ascii, string-ascii)`
Register new weather pattern.
```clarity
(contract-call? .sky-cast add-pattern u4 "fog-layer" "Dense low-altitude moisture systems")
;; Returns: (ok uint) or error
;; Errors: ERR-NO-ACCESS, ERR-BAD-PATTERN, ERR-ID-EXISTS
```

#### `update-accuracy(uint, uint)`
Update pattern accuracy rating.
```clarity
(contract-call? .sky-cast update-accuracy u1 u90)
;; Returns: (ok bool) or error
;; Errors: ERR-NO-ACCESS, ERR-MISSING, ERR-INVALID-DATA
```

#### `set-threshold(uint)`
Set minimum confidence threshold.
```clarity
(contract-call? .sky-cast set-threshold u70)
;; Returns: (ok uint) or error
;; Errors: ERR-NO-ACCESS, ERR-INVALID-DATA
```

#### `handoff(principal)`
Transfer forecaster role.
```clarity
(contract-call? .sky-cast handoff 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
;; Returns: (ok principal) or error
;; Errors: ERR-NO-ACCESS
```

#### `shutdown()`
Take station offline.
```clarity
(contract-call? .sky-cast shutdown)
;; Returns: (ok bool) or error
;; Errors: ERR-NO-ACCESS
```

#### `boot()`
Bring station online.
```clarity
(contract-call? .sky-cast boot)
;; Returns: (ok bool) or error
;; Errors: ERR-NO-ACCESS
```

### State-Changing Functions (Anyone)

#### `predict(uint, uint)`
Generate weather forecast with temperature and pressure.
```clarity
(contract-call? .sky-cast predict u285 u1013)
;; Returns: (ok uint) - forecast result
;; Errors: ERR-OFFLINE, ERR-INVALID-DATA, ERR-LOW-CONFIDENCE
```

#### `regional-predict(uint, uint, uint)`
Generate region-specific forecast.
```clarity
(contract-call? .sky-cast regional-predict u5 u285 u1013)
;; Returns: (ok uint) or error
;; Errors: ERR-OFFLINE, ERR-INVALID-DATA
```

## Usage Examples

### Basic Forecasting
```clarity
;; Check active pattern
(contract-call? .sky-cast which-live)
;; Returns: u1 (sun-stable)

;; Make forecast with temp=285K, pressure=1013hPa
(contract-call? .sky-cast predict u285 u1013)
;; Returns: (ok u1298) - sun-stable uses addition

;; View forecast details
(contract-call? .sky-cast peek-cast u1)
```

### Switching Patterns for Storm
```clarity
;; Forecaster switches to storm pattern
(contract-call? .sky-cast swap u2)

;; Now predictions use exponential formula
(contract-call? .sky-cast predict u290 u980)
;; Returns: (ok u278452000) - storm-chaos uses 290 × 980²
```

### Regional Forecasting
```clarity
;; Make region-specific forecast (region 5)
(contract-call? .sky-cast regional-predict u5 u285 u1013)

;; Check regional usage
(contract-call? .sky-cast get-regional-count u5 u1)
```

### Custom Pattern Creation
```clarity
;; Forecaster creates hurricane model
(contract-call? .sky-cast add-pattern u4 "hurricane-spiral" "Tropical cyclone dynamics")

;; Set accuracy based on historical data
(contract-call? .sky-cast update-accuracy u4 u68)
```

## Meteorological Data Guide

### Temperature (Kelvin)
| Value | Celsius | Description |
|-------|---------|-------------|
| 233K | -40°C | Extreme cold |
| 273K | 0°C | Freezing point |
| 285K | 12°C | Cool |
| 293K | 20°C | Comfortable |
| 303K | 30°C | Hot |
| 313K | 40°C | Very hot |

### Pressure (Hectopascals)
| Value | Description |
|-------|-------------|
| 950 hPa | Very low (hurricane) |
| 980 hPa | Low (storm system) |
| 1013 hPa | Standard sea level |
| 1030 hPa | High (fair weather) |
| 1050 hPa | Very high (blocking high) |

## Confidence System

Confidence is calculated based on:
1. **Temperature-Pressure Balance**: Ratios closer to expected norms = higher confidence
2. **Pattern Reliability**: Historical accuracy of active pattern
3. **Data Quality**: Input validation and range checking

### Confidence Levels
- **90-100%**: Excellent - Very reliable forecast
- **75-89%**: Good - Reliable with minor uncertainty
- **60-74%**: Fair - Moderate reliability
- **Below 60%**: Poor - High uncertainty, use caution

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-NO-ACCESS | Not authorized as forecaster |
| u101 | ERR-BAD-PATTERN | Invalid pattern specification |
| u102 | ERR-MISSING | Pattern doesn't exist |
| u103 | ERR-ALREADY | Already using pattern |
| u104 | ERR-ID-EXISTS | Pattern ID registered |
| u105 | ERR-OFFLINE | Station offline |
| u106 | ERR-INVALID-DATA | Invalid input data |
| u107 | ERR-OUT-OF-RANGE | Value out of range |
| u108 | ERR-LOW-CONFIDENCE | Below confidence threshold |

## Integration Guide

```javascript
// Connect to contract
const contract = 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.sky-cast';

// Make forecast
const result = await callPublic('predict', [285, 1013]);

// Check confidence
const cast = await callReadOnly('peek-cast', [1]);
console.log(`Confidence: ${cast.confidence}%`);

// View stats
const stats = await callReadOnly('get-caster-stats', [userAddress]);
```

## Real-World Applications

- **Agriculture**: Crop planning and irrigation scheduling
- **Aviation**: Flight planning and safety
- **Energy**: Wind/solar power forecasting
- **Emergency Management**: Disaster preparedness
- **Insurance**: Weather-based parametric insurance
- **Events**: Outdoor event planning
- **Shipping**: Maritime route optimization

## Roadmap

- [ ] 3D atmospheric modeling
- [ ] Machine learning integration
- [ ] Satellite data oracles
- [ ] Multi-day forecasts
- [ ] Severe weather alerts
- [ ] Climate trend analysis
