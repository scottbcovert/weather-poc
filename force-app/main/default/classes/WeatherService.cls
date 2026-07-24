/**
 * Weather-by-zip PoC service.
 * Recreation of the integration Jack Gimbert built live on the Walters954 channel:
 * https://www.youtube.com/watch?v=XDDQHpT6a0E
 *
 * Uses keyless public APIs:
 *   Zippopotam.us  — zip code -> lat/lon
 *   api.weather.gov (NWS) — lat/lon -> forecast grid -> conditions
 */
public with sharing class WeatherService {
    private static final String GEO_ENDPOINT = 'https://api.zippopotam.us/us/';
    private static final String NWS_ENDPOINT = 'https://api.weather.gov';

    public class Conditions {
        @AuraEnabled
        public String city;
        @AuraEnabled
        public String state;
        @AuraEnabled
        public Integer temperature;
        @AuraEnabled
        public String temperatureUnit;
        @AuraEnabled
        public String shortForecast;
        @AuraEnabled
        public String windSpeed;
    }

    @AuraEnabled
    public static Conditions getCurrentConditions(String zipCode) {
        // 1. Zip code -> lat/lon + place name
        Map<String, Object> geo = (Map<String, Object>) JSON.deserializeUntyped(
            get(GEO_ENDPOINT + zipCode).getBody()
        );
        Map<String, Object> place = (Map<String, Object>) ((List<Object>) geo.get('places'))[0];

        // 2. lat/lon -> NWS forecast grid for that point
        Map<String, Object> point = (Map<String, Object>) JSON.deserializeUntyped(
            get(NWS_ENDPOINT + '/points/' + place.get('latitude') + ',' + place.get('longitude')).getBody()
        );
        String forecastUrl = (String) ((Map<String, Object>) point.get('properties')).get('forecast');

        // 3. Forecast grid -> periods; the first period is the current one
        Map<String, Object> forecast = (Map<String, Object>) JSON.deserializeUntyped(get(forecastUrl).getBody());
        Map<String, Object> current = (Map<String, Object>) ((List<Object>) ((Map<String, Object>) forecast.get('properties'))
                .get('periods'))[0];

        Conditions result = new Conditions();
        result.city = (String) place.get('place name');
        result.state = (String) place.get('state abbreviation');
        result.temperature = Integer.valueOf(String.valueOf(current.get('temperature')));
        result.temperatureUnit = (String) current.get('temperatureUnit');
        result.shortForecast = (String) current.get('shortForecast');
        result.windSpeed = (String) current.get('windSpeed');
        return result;
    }

    private static HttpResponse get(String url) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setHeader('User-Agent', 'weather-poc (Salesforce app)');
        return new Http().send(req);
    }
}
