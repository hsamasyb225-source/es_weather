import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:untitled7/models/open_meteo_model.dart';
import '../services/weather_api_client.dart';
import 'weather_state.dart';

class WeatherCubit extends Cubit<WeatherState> {
  final WeatherApiClient _apiClient;

  WeatherCubit(this._apiClient) : super(const WeatherState.initial());

  Future<void> getWeather(String cityName) async {
    final cleanCity = cityName.trim();
    if (cleanCity.isEmpty) return;

    emit(const WeatherState.loading());

    try {
      final WeatherModel weather = await _apiClient.getWeatherByCity(cleanCity);
      emit(WeatherState.success(weather));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        emit(WeatherState.error('لم يتم العثور على المدينة: $cleanCity'));
      } else if (e.response != null) {
        emit(WeatherState.error('خطأ في الخادم: ${e.response?.statusCode}'));
      } else {
        emit(const WeatherState.error('تعذر الاتصال بالخادم، تحقق من الإنترنت'));
      }
    } catch (e) {
      emit(WeatherState.error(e.toString().replaceAll('Exception: ', '')));
    }
  }
}
