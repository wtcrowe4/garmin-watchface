import Toybox.ActivityMonitor;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Position;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;
import Toybox.Weather;

class StarterWatchFaceView extends WatchUi.WatchFace {

    private const HEADER_Y = 22;
    private const TIME_X = 28;
    private const TIME_Y = 92;
    private const STATUS_Y = 146;
    private const STATUS_TWO_Y = 162;
    private const READOUT_TOP_Y = 34;
    private const READOUT_MID_Y = 112;
    private const READOUT_LOW_Y = 186;
    private const CORNER_READOUT_WIDTH = 64;
    private const SIDE_READOUT_WIDTH = 52;
    private const GRAPH_LEFT_X = 126;
    private const GRAPH_BASE_Y = 228;
    private const GRAPH_BAR_WIDTH = 8;
    private const GRAPH_BAR_GAP = 4;
    private const GRAPH_BAR_COUNT = 7;
    private const RAD_TO_DEG = 57.2957795;

    public function initialize() {
        WatchFace.initialize();
    }

    public function onUpdate(dc as Dc) as Void {
        var clockTime = System.getClockTime();
        var deviceSettings = System.getDeviceSettings();
        var calendar = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        var activityInfo = ActivityMonitor.getInfo();
        var systemStats = System.getSystemStats();
        var weather = Weather.getCurrentConditions();
        var positionInfo = Position.getInfo();
        var width = dc.getWidth();
        var height = dc.getHeight();

        drawBackground(dc, width, height);
        drawTacticalLayout(dc, width, height, clockTime, deviceSettings, calendar, activityInfo, systemStats, weather, positionInfo);
    }

    private function drawBackground(dc as Dc, width as Number, height as Number) as Void {
        var centerX = width / 2;
        var centerY = height / 2;

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.fillRectangle(0, 0, width, height);

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(centerX, centerY, 130);
        dc.drawCircle(centerX, centerY, 104);
        dc.drawCircle(centerX, centerY, 74);
        dc.drawCircle(centerX, centerY, 56);

        dc.drawLine(centerX - 118, centerY, centerX - 88, centerY);
        dc.drawLine(centerX + 88, centerY, centerX + 118, centerY);
        dc.drawLine(centerX, centerY - 118, centerX, centerY - 88);
        dc.drawLine(centerX, centerY + 88, centerX, centerY + 118);

        dc.drawLine(28, 206, 88, 206);
        dc.drawLine(width - 88, 206, width - 28, 206);
        dc.drawLine(110, 228, 250, 228);

        dc.setColor(Graphics.COLOR_BLUE, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(centerX, 14, 3);
        dc.fillCircle(centerX, height - 14, 3);

        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(14, centerY, 3);
        dc.fillCircle(width - 14, centerY, 3);
    }

    private function drawTacticalLayout(dc as Dc, width as Number, height as Number, clockTime as System.ClockTime, deviceSettings as System.DeviceSettings, calendar as Gregorian.Info, activityInfo as ActivityMonitor.Info, systemStats as System.Stats, weather as Weather.CurrentConditions or Null, positionInfo as Position.Info) as Void {
        drawHeader(dc, width, calendar, deviceSettings.phoneConnected);
        drawTimeBlock(dc, clockTime, deviceSettings.is24Hour);

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(width / 2, STATUS_Y, Graphics.FONT_XTINY, formatGpsQuality(positionInfo) + "  " + formatPressure(weather), Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(width / 2, STATUS_TWO_Y, Graphics.FONT_XTINY, formatCondition(getWeatherCondition(weather)) + "  " + formatWindSpeed(getWindSpeed(weather), deviceSettings), Graphics.TEXT_JUSTIFY_CENTER);

        drawReadout(dc, 20, READOUT_TOP_Y, CORNER_READOUT_WIDTH, "BAT", formatPercent(systemStats.battery), Graphics.COLOR_YELLOW, false);
        drawReadout(dc, width - 20 - CORNER_READOUT_WIDTH, READOUT_TOP_Y, CORNER_READOUT_WIDTH, "TEMP", formatTemperature(getWeatherTemperature(weather), deviceSettings), Graphics.COLOR_GREEN, true);
        drawReadout(dc, 10, READOUT_MID_Y, SIDE_READOUT_WIDTH, "HR", formatHeartRate(getLatestHeartRate()), Graphics.COLOR_RED, false);
        drawReadout(dc, width - 10 - SIDE_READOUT_WIDTH, READOUT_MID_Y, SIDE_READOUT_WIDTH, "HDG", formatHeading(positionInfo.heading), Graphics.COLOR_ORANGE, true);
        drawReadout(dc, 20, READOUT_LOW_Y, CORNER_READOUT_WIDTH, "ALT", formatAltitude(positionInfo.altitude, deviceSettings), Graphics.COLOR_BLUE, false);
        drawReadout(dc, width - 20 - CORNER_READOUT_WIDTH, READOUT_LOW_Y, CORNER_READOUT_WIDTH, "WND", formatWindSpeed(getWindSpeed(weather), deviceSettings), Graphics.COLOR_LT_GRAY, true);

        drawStepTelemetry(dc, activityInfo, width, height);

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(width / 2, height - 18, Graphics.FONT_XTINY, formatCoordinateString(positionInfo), Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function drawHeader(dc as Dc, width as Number, calendar as Gregorian.Info, phoneConnected as Boolean) as Void {
        var dayText = abbreviate(calendar.day_of_week.toString(), 3).toUpper();
        var monthText = abbreviate(calendar.month.toString(), 3).toUpper();
        var dateText = dayText + "  " + monthText + " " + calendar.day.toString();

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(width / 2, HEADER_Y, Graphics.FONT_XTINY, dateText, Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(phoneConnected ? Graphics.COLOR_GREEN : Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle((width / 2) + 72, HEADER_Y - 1, 3);
    }

    private function drawTimeBlock(dc as Dc, clockTime as System.ClockTime, is24Hour as Boolean) as Void {
        var hour = clockTime.hour;
        var suffixText = "24H";

        if (!is24Hour) {
            suffixText = hour >= 12 ? "PM" : "AM";
            hour = hour % 12;

            if (hour == 0) {
                hour = 12;
            }
        }

        var timeText = hour.toString() + ":" + padTwo(clockTime.min);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(TIME_X, TIME_Y, Graphics.FONT_NUMBER_MEDIUM, timeText, Graphics.TEXT_JUSTIFY_LEFT);

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(TIME_X, TIME_Y + 18, 138, TIME_Y + 18);
        dc.drawLine(160, TIME_Y + 18, 236, TIME_Y + 18);

        dc.setColor(Graphics.COLOR_BLUE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(202, TIME_Y + 8, Graphics.FONT_TINY, suffixText, Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawReadout(dc as Dc, x as Number, y as Number, width as Number, label as String, value as String, accentColor as Graphics.ColorType, alignRight as Boolean) as Void {
        dc.setColor(accentColor, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(x, y + 10, x + width, y + 10);

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(alignRight ? x + width : x, y, Graphics.FONT_XTINY, label, alignRight ? Graphics.TEXT_JUSTIFY_RIGHT : Graphics.TEXT_JUSTIFY_LEFT);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(alignRight ? x + width : x, y + 14, Graphics.FONT_SMALL, value, alignRight ? Graphics.TEXT_JUSTIFY_RIGHT : Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawStepTelemetry(dc as Dc, activityInfo as ActivityMonitor.Info, width as Number, height as Number) as Void {
        var steps = getSteps(activityInfo);
        var stepGoal = getStepGoal(activityInfo);
        var ratio = 0.0;

        if (stepGoal > 0) {
            ratio = steps * 1.0 / stepGoal;
        }

        if (ratio > 1.0) {
            ratio = 1.0;
        }

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(24, height - 56, Graphics.FONT_XTINY, "STEPS", Graphics.TEXT_JUSTIFY_LEFT);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(24, height - 40, Graphics.FONT_SMALL, formatCompactNumber(steps), Graphics.TEXT_JUSTIFY_LEFT);

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(width - 24, height - 56, Graphics.FONT_XTINY, formatCompactNumber(stepGoal), Graphics.TEXT_JUSTIFY_RIGHT);

        var barIndex = 0;
        while (barIndex < GRAPH_BAR_COUNT) {
            var barX = GRAPH_LEFT_X + (barIndex * (GRAPH_BAR_WIDTH + GRAPH_BAR_GAP));
            var barHeight = 8 + (barIndex * 4);
            var fillThreshold = (barIndex + 1) * 1.0 / GRAPH_BAR_COUNT;

            dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_DK_GRAY);
            dc.fillRectangle(barX, GRAPH_BASE_Y - barHeight, GRAPH_BAR_WIDTH, barHeight);

            if (ratio >= fillThreshold) {
                dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_GREEN);
                dc.fillRectangle(barX, GRAPH_BASE_Y - barHeight, GRAPH_BAR_WIDTH, barHeight);
            }

            barIndex += 1;
        }
    }

    private function getLatestHeartRate() as Number or Null {
        var iterator = ActivityMonitor.getHeartRateHistory(null, true);
        var checked = 0;

        while (checked < 6) {
            var sample = iterator.next();

            if (sample == null) {
                return null;
            }

            if (sample.heartRate != null && sample.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) {
                return sample.heartRate;
            }

            checked += 1;
        }

        return null;
    }

    private function formatHeartRate(value as Number or Null) as String {
        if (value == null) {
            return "--";
        }

        return value.toString();
    }

    private function getSteps(activityInfo as ActivityMonitor.Info) as Number {
        var steps = activityInfo.steps;

        if (steps == null) {
            return 0;
        }

        return steps;
    }

    private function getStepGoal(activityInfo as ActivityMonitor.Info) as Number {
        var stepGoal = activityInfo.stepGoal;

        if (stepGoal == null || stepGoal <= 0) {
            return 10000;
        }

        return stepGoal;
    }

    private function getWeatherCondition(weather as Weather.CurrentConditions or Null) as Number or Null {
        if (weather == null) {
            return null;
        }

        return weather.condition;
    }

    private function getWeatherTemperature(weather as Weather.CurrentConditions or Null) as Numeric or Null {
        if (weather == null) {
            return null;
        }

        return weather.temperature;
    }

    private function getWindSpeed(weather as Weather.CurrentConditions or Null) as Float or Null {
        if (weather == null) {
            return null;
        }

        return weather.windSpeed;
    }

    private function formatPercent(value as Number or Float or Null) as String {
        if (value == null) {
            return "--";
        }

        return value.format("%.0f") + "%";
    }

    private function formatCompactNumber(value as Number) as String {
        if (value >= 1000) {
            return (value / 1000.0).format("%.1f") + "k";
        }

        return value.toString();
    }

    private function formatTemperature(value as Numeric or Null, deviceSettings as System.DeviceSettings) as String {
        if (value == null) {
            return "--";
        }

        var converted = value * 1.0;
        var unit = "C";

        if (deviceSettings.temperatureUnits == System.UNIT_STATUTE) {
            converted = (converted * 9.0 / 5.0) + 32.0;
            unit = "F";
        }

        return converted.format("%.0f") + unit;
    }

    private function formatWindSpeed(value as Float or Null, deviceSettings as System.DeviceSettings) as String {
        if (value == null) {
            return "--";
        }

        if (deviceSettings.distanceUnits == System.UNIT_STATUTE) {
            return (value * 2.23694).format("%.0f") + "MPH";
        }

        return (value * 3.6).format("%.0f") + "KMH";
    }

    private function formatAltitude(value as Float or Null, deviceSettings as System.DeviceSettings) as String {
        if (value == null) {
            return "--";
        }

        if (deviceSettings.elevationUnits == System.UNIT_STATUTE) {
            return (value * 3.28084).format("%.0f") + "FT";
        }

        return value.format("%.0f") + "M";
    }

    private function formatPressure(weather as Weather.CurrentConditions or Null) as String {
        if (weather == null) {
            return "P --";
        }

        var pressure = weather.pressure;

        if (pressure == null) {
            return "P --";
        }

        return "P " + (pressure / 100.0).format("%.0f");
    }

    private function formatHeading(value as Float or Null) as String {
        if (value == null) {
            return "--";
        }

        var degrees = value * RAD_TO_DEG;

        while (degrees < 0) {
            degrees += 360.0;
        }

        while (degrees >= 360.0) {
            degrees -= 360.0;
        }

        return degrees.format("%.0f");
    }

    private function formatGpsQuality(positionInfo as Position.Info) as String {
        if (positionInfo.accuracy == Position.QUALITY_GOOD) {
            return "GPS GOOD";
        }

        if (positionInfo.accuracy == Position.QUALITY_USABLE) {
            return "GPS USE";
        }

        if (positionInfo.accuracy == Position.QUALITY_POOR) {
            return "GPS POOR";
        }

        if (positionInfo.accuracy == Position.QUALITY_LAST_KNOWN) {
            return "GPS LAST";
        }

        return "GPS NOFIX";
    }

    private function formatCoordinateString(positionInfo as Position.Info) as String {
        var location = positionInfo.position;

        if (location == null) {
            return "MGRS --";
        }

        return abbreviate(location.toGeoString(Position.GEO_MGRS), 18);
    }

    private function formatCondition(condition as Number or Null) as String {
        if (condition == null) {
            return "WX --";
        }

        if (condition == Weather.CONDITION_CLEAR) {
            return "CLR";
        }

        if (condition == Weather.CONDITION_PARTLY_CLOUDY) {
            return "PCLD";
        }

        if (condition == Weather.CONDITION_MOSTLY_CLOUDY) {
            return "CLDY";
        }

        if (condition == Weather.CONDITION_RAIN) {
            return "RAIN";
        }

        if (condition == Weather.CONDITION_SNOW) {
            return "SNOW";
        }

        if (condition == Weather.CONDITION_WINDY) {
            return "WIND";
        }

        if (condition == Weather.CONDITION_THUNDERSTORMS) {
            return "TSTM";
        }

        if (condition == Weather.CONDITION_FOG) {
            return "FOG";
        }

        return "WX";
    }

    private function abbreviate(value as String, maxLength as Number) as String {
        if (value.length() <= maxLength) {
            return value;
        }

        var shortened = value.substring(0, maxLength);

        if (shortened == null) {
            return value;
        }

        return shortened;
    }

    private function padTwo(value as Number) as String {
        if (value < 10) {
            return "0" + value.toString();
        }

        return value.toString();
    }
}