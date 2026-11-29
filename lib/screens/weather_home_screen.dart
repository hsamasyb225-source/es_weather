import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/weather_cubit.dart';
import '../cubits/weather_state.dart';
import '../models/open_meteo_model.dart';
import '../services/weather_api_client.dart';

class WeatherHomeScreen extends StatefulWidget {
  const WeatherHomeScreen({super.key});

  @override
  State<WeatherHomeScreen> createState() => _WeatherHomeScreenState();
}

class _WeatherHomeScreenState extends State<WeatherHomeScreen> {
  final TextEditingController _cityController = TextEditingController();

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  // تغيير ألوان الخلفية تلقائياً حسب حالة الطقس (نهاري/ليلي)
  List<Color> _getGradientColors(String? iconCode) {
    if (iconCode == null) {
      return [const Color(0xFF1E3C72), const Color(0xFF2A5298)];
    }
    if (iconCode.endsWith('n')) {
      return [const Color(0xFF0F2027), const Color(0xFF203A43), const Color(0xFF2C5364)];
    }
    if (iconCode.startsWith('09') || iconCode.startsWith('10') || iconCode.startsWith('11')) {
      return [const Color(0xFF373B44), const Color(0xFF4286f4)];
    }
    return [const Color(0xFF2980B9), const Color(0xFF6DD5FA)];
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // تمرير WeatherApiClient إلى WeatherCubit وجلب طقس عجمان تلقائياً عند الفتح
      create: (_) => WeatherCubit(WeatherApiClient(Dio()))..getWeather('عجمان'),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: BlocBuilder<WeatherCubit, WeatherState>(
            builder: (context, state) {
              // استخراج كود الأيقونة في حالة نجاح الجلب لتلوين الخلفية
              final iconCode = state.maybeWhen(
                success: (weather) => weather.weather.first.icon,
                orElse: () => null,
              );

              return AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: _getGradientColors(iconCode),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Column(
                      children: [
                        // 1. شريط البحث في الأعلى
                        _buildSearchBar(context),
                        const SizedBox(height: 20),

                        // 2. منطقة عرض بيانات الطقس حسب الحالة
                        Expanded(
                          child: _buildBodyContent(state),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    void onSearch() {
      final cityName = _cityController.text.trim();
      if (cityName.isNotEmpty) {
        context.read<WeatherCubit>().getWeather(cityName);
        FocusScope.of(context).unfocus(); // إغلاق لوحة المفاتيح
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: TextField(
        controller: _cityController,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => onSearch(),
        decoration: InputDecoration(
          hintText: 'ابحث عن مدينة (مثلاً: بوخارست، دبي، دمشق)...',
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          suffixIcon: IconButton(
            icon: const Icon(Icons.search_rounded, color: Colors.white),
            onPressed: onSearch,
          ),
        ),
      ),
    );
  }

  Widget _buildBodyContent(WeatherState state) {
    return state.when(
      initial: () => const SizedBox(),
      loading: () => const Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
      error: (message) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_off_rounded, color: Colors.white70, size: 64),
            const SizedBox(height: 12),
            Text(
              message,
              style: const TextStyle(color: Colors.white, fontSize: 18),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      success: (weather) => SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 10),
            // اسم المدينة والدولة
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.location_on_rounded, color: Colors.white, size: 24),
                const SizedBox(width: 6),
                Text(
                  '${weather.name}${weather.sys.country != null ? '، ${weather.sys.country}' : ''}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // أيقونة الطقس الرسمية من OpenWeatherMap
            Image.network(
              weather.iconUrl,
              width: 120,
              height: 120,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.wb_cloudy_rounded,
                size: 100,
                color: Colors.white,
              ),
            ),

            // درجة الحرارة الحالية
            Text(
              '${weather.main.temp.round()}°',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 80,
                fontWeight: FontWeight.w300,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 8),

            // وصف حالة الطقس بالعربية
            Text(
              weather.description,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),

            // الصغرى والعظمى + المحسوسة
            Text(
              'العظمى ${weather.main.tempMax.round()}°  •  الصغرى ${weather.main.tempMin.round()}°  •  المحسوسة ${weather.main.feelsLike.round()}°',
              style: TextStyle(
                color: Colors.white.withOpacity(0.85),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 30),

            // شبكة بطاقات التفاصيل الزجاجية (Glassmorphism Grid)
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.5,
              children: [
                _buildGlassCard(
                  icon: Icons.water_drop_outlined,
                  title: 'الرطوبة',
                  value: '${weather.main.humidity}%',
                ),
                _buildGlassCard(
                  icon: Icons.air_rounded,
                  title: 'سرعة الرياح',
                  value: '${weather.wind.speed} م/ث',
                ),
                _buildGlassCard(
                  icon: Icons.speed_rounded,
                  title: 'الضغط الجوي',
                  value: '${weather.main.pressure} hPa',
                ),
                _buildGlassCard(
                  icon: weather.rain != null ? Icons.umbrella_rounded : Icons.visibility_outlined,
                  title: weather.rain != null ? 'كمية المطر (ساعة)' : 'مدى الرؤية',
                  value: weather.rain != null
                      ? '${weather.rain!.oneHour ?? 0} ملم'
                      : '${(weather.visibility / 1000).toStringAsFixed(1)} كم',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white70, size: 20),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
