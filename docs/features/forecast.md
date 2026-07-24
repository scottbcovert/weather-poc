# Feature Spec: 5-Day Forecast

Extend the app from current conditions to a 5-day forecast.

## Requirements

1. New Apex class `force-app/main/default/classes/WeatherForecastService.cls` (+ meta XML, apiVersion 61.0):
   - `@AuraEnabled public static List<ForecastPeriod> getForecast(String zipCode)` returning up to 10 NWS forecast periods (day + night per day = 5 days).
   - `ForecastPeriod` inner class with `@AuraEnabled` fields: `name`, `temperature` (Integer), `temperatureUnit`, `shortForecast`.
   - Follow the exact callout chain and JSON-parsing style already used in `WeatherService.cls` (Zippopotam → NWS points → forecast URL → properties.periods). `WeatherService.cls` itself must not change.
2. New test class `WeatherForecastServiceTest.cls` (+ meta XML) using an `HttpCalloutMock`, modeled on `WeatherServiceTest.cls`, asserting period count and first-period fields.
3. Update only the `weatherSearch` LWC to also fetch and render the forecast below the current conditions: one line per period — `{name}: {temperature}°{temperatureUnit} — {shortForecast}`. The existing current-conditions UI stays unchanged.
4. Add a `classAccesses` entry for `WeatherForecastService` to the `Weather_User` permission set.

## Constraints

- Touch only the files listed above; keep the new Apex class under 80 lines.
- Match existing code style (4-space indent, single quotes); no new npm dependencies.
- Out of scope: deployment — every branch is deployed and tested manually in its own scratch org.
