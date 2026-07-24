// Smoke test: live current conditions for Miami, FL
WeatherService.Conditions c = WeatherService.getCurrentConditions('33101');
System.debug('=== ' + c.city + ', ' + c.state + ' ===');
System.debug(c.temperature + '°' + c.temperatureUnit + ' — ' + c.shortForecast + ' — Wind ' + c.windSpeed);
