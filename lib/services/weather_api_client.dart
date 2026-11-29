import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/open_meteo_model.dart';

part 'weather_api_client.g.dart';

@RestApi(baseUrl: "https://api.openweathermap.org/data/2.5")
abstract class WeatherApiClient {
  factory WeatherApiClient(Dio dio, {String baseUrl}) = _WeatherApiClient;

  @GET("/weather")
  Future<WeatherModel> getWeatherByCity(
      @Query("q") String cityName, {
        @Query("appid") String apiKey = '2e094e0383e803edb4593d33ce8067b2',
        @Query("units") String units = "metric",
        @Query("lang") String lang = "ar",
      });
}
