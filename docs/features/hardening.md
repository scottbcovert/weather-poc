# Feature Spec: Production Hardening

`WeatherService.cls` currently has no error handling at all. Make it production-grade.

## Requirements

1. Modify only `force-app/main/default/classes/WeatherService.cls` and `WeatherServiceTest.cls`:
   - Validate input: null/blank or non-5-digit zip → throw `AuraHandledException` with a clear message.
   - Set a 10-second timeout on every callout.
   - Check every HTTP status code; on non-200 (including a zip Zippopotam can't find, which returns 404) throw `AuraHandledException` with a user-friendly message that names which lookup failed — never expose a raw JSON parse error to the UI.
2. Expand `WeatherServiceTest.cls` to cover: the happy path (keep the existing test), invalid zip input, a 404 from the geocode API, and a 500 from the NWS API. Use mock variants that return the failing status codes. Target 100% coverage of `WeatherService`.

## Constraints

- The public method signature `getCurrentConditions(String zipCode)` must not change (the LWC depends on it).
- Touch no other files; match existing code style (4-space indent, single quotes).
- Out of scope: deployment — every branch is deployed and tested manually in its own scratch org.
