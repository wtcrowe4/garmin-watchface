# Garmin Watchface Data Catalog

## Purpose

This note catalogs the most useful data sources currently verified in the installed Connect IQ SDK for the fenix 7X watch-face project.

## Verified Core Modules

- `Toybox.ActivityMonitor`
- `Toybox.Complications`
- `Toybox.Position`
- `Toybox.Sensor`
- `Toybox.System`
- `Toybox.Time`
- `Toybox.UserProfile`
- `Toybox.Weather`

## Permissions Confirmed In SDK Samples

- `Positioning`
- `Sensor`
- `UserProfile`

## Data Available For Watch-Face Use

### Core / System

- Current time
- Date
- 12/24 hour preference
- Battery percent
- Phone connected status
- Notification count
- Device unit preferences for distance, elevation, temperature

### ActivityMonitor

- Steps
- Distance
- Calories
- Floors climbed
- Floors descended
- Active minutes
- Move bar level
- Meters climbed
- Meters descended
- Recent heart rate via heart-rate history

### Weather

- Current weather condition
- Current temperature
- Feels-like temperature
- High temperature
- Low temperature
- Wind speed
- Pressure
- Relative humidity
- Cloud cover
- Chance of precipitation
- UV index
- Dew point
- Observation time
- Observation location
- Daily forecast
- Hourly forecast
- Sunrise by location and date
- Sunset by location and date

### Position / Navigation

- Latitude / longitude
- MGRS coordinate formatting
- Decimal degree formatting
- Degree-minute formatting
- Degree-minute-second formatting
- GPS altitude
- Heading
- GPS speed
- GPS timestamp
- GPS fix quality
- One-shot location acquisition
- Continuous location tracking

### Sensor

- Altitude
- Heading
- Pressure
- Temperature
- Speed
- Heart rate
- Oxygen saturation
- Accelerometer values
- Gyroscope values
- Magnetometer values
- Beat-to-beat heart interval data

### Complications

- Battery
- Steps
- Calories
- Floors climbed
- Intensity minutes
- Date
- Weekday/month-day
- Current weather
- Forecast weather 1 day
- Forecast weather 2 day
- Forecast weather 3 day
- Calendar events
- Sunrise
- Sunset
- Altitude
- Sea-level pressure
- Notification count
- Heart rate
- Stress
- Body Battery
- Pulse Ox
- Respiration rate
- Solar input
- Current temperature
- High / low temperature
- Last golf round score

### UserProfile

- Profile access with `UserProfile` permission
- Heart-rate zones
- Current sport
- Current sport and subsport
- Functional threshold power
- User activity history

## Best Data For Each Face Type

### Tactical / Field

- Time
- Battery
- Phone link state
- Heading
- Altitude
- Pressure
- Wind
- Current temperature
- Current weather condition
- GPS quality
- MGRS coordinates
- Sunrise / sunset

### Golf

- Time
- Battery
- Current weather
- Temperature
- Wind
- Last golf round score
- Sunrise / sunset

### Fishing / Outdoors

- Time
- Battery
- Current weather
- Temperature
- Pressure
- Wind
- Sunrise / sunset
- GPS coordinates
- Heading

### Everyday

- Time
- Date
- Battery
- Temperature
- Weather condition
- Heart rate
- Notifications

## Practical Constraints

- Weather is cached weather data. It depends on Garmin weather availability on the device.
- Position and heading are most useful with `Positioning` permission and a valid fix.
- High-frequency sensor use can increase battery drain.
- A tactical face can show a lot of data, but not all data should update aggressively.
- For watch-face battery life, prefer cached or low-cost data first, then add sensors only when they clearly improve the design.

## Recommended Tactical Shortlist

- Time
- Date
- Battery
- Temperature
- Weather condition
- Wind
- Pressure
- Heading
- Altitude
- GPS quality
- MGRS coordinates
- Heart rate
- Sunrise / sunset

## Other APIs Worth Exploring Next

These modules are present in the installed SDK docs and are worth deeper research for future variants:

- `Toybox.Attention`
  - alerts, status signaling, haptics-related UX ideas
- `Toybox.Communications`
  - phone-backed or network-backed custom data, if watch-face constraints allow it
- `Toybox.SensorHistory`
  - historical sensor trends instead of only current values
- `Toybox.PersistedContent`
  - caching or storing richer local state if future layouts need it
- `Toybox.ActivityRecording`
  - more advanced activity context, probably more relevant to apps than a face, but still worth understanding
- `Toybox.AntPlus`
  - external sensor integrations for niche outdoor or vehicle use cases

## Research Questions

- Is a magnetometer-driven compass widget better than GPS heading for the tactical face?
- Is there a clean way to expose sunrise and sunset without making the layout too busy?
- Is there a useful golf-specific API beyond `Last Golf Round Score` that is practical in a watch face?
- Is there a phone-backed way to add moon phase, tide, or fishing-specific conditions later?
- Should a future layout use system complications directly instead of custom formatting for some fields?
