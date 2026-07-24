@IsTest
private class WeatherServiceTest {
    private class WeatherApiMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            String url = req.getEndpoint();
            if (url.contains('zippopotam')) {
                res.setBody(
                    '{"post code":"33101","places":[{"place name":"Miami","state abbreviation":"FL","latitude":"25.7791","longitude":"-80.1978"}]}'
                );
            } else if (url.contains('/points/')) {
                res.setBody('{"properties":{"forecast":"https://api.weather.gov/gridpoints/MFL/110,50/forecast"}}');
            } else {
                res.setBody(
                    '{"properties":{"periods":[{"name":"Today","temperature":88,"temperatureUnit":"F","shortForecast":"Sunny","windSpeed":"10 mph"}]}}'
                );
            }
            return res;
        }
    }

    @IsTest
    static void returnsCurrentConditionsForZip() {
        Test.setMock(HttpCalloutMock.class, new WeatherApiMock());

        Test.startTest();
        WeatherService.Conditions conditions = WeatherService.getCurrentConditions('33101');
        Test.stopTest();

        Assert.areEqual('Miami', conditions.city);
        Assert.areEqual('FL', conditions.state);
        Assert.areEqual(88, conditions.temperature);
        Assert.areEqual('Sunny', conditions.shortForecast);
    }
}
