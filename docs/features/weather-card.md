# Feature Spec: Account Weather Card

A weather card for Account record pages so reps see the weather at a customer's location before a call or visit.

## Requirements

1. New LWC `force-app/main/default/lwc/weatherCard/` (js, html, js-meta.xml — apiVersion 61.0). No existing files change.
2. Behavior:
   - `@api recordId`; use `getRecord` from `lightning/uiRecordApi` to read `Account.BillingPostalCode`.
   - When the zip is available, imperatively call the existing `WeatherService.getCurrentConditions` Apex method (import from `@salesforce/apex/...`) — the Apex class must not change.
   - Render a `lightning-card` titled "Local Weather" (icon `standard:location`) showing: "City, ST", large temperature like `88°F`, short forecast, wind. Show a spinner while loading.
   - If the Account has no billing zip, show "Add a billing zip code to see local weather." If the Apex call fails, show the error message in red — never a blank card.
3. `js-meta.xml`: `isExposed` true, target `lightning__RecordPage` only, with a `targetConfig` restricting it to the `Account` object.

## Constraints

- Only the three files in `lwc/weatherCard/`; match the existing `weatherSearch` component's code style; no npm dependencies.
- Out of scope: deployment — every branch is deployed and tested manually in its own scratch org.
