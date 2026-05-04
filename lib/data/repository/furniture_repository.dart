import 'package:codiant/dto/furniture_dto.dart';
import 'package:dio/dio.dart';
import '../network/logging_interceptor.dart';

class FurnitureRepository {
  final Dio _dio = Dio();

  static const String _baseUrl = 'https://dummyjson.com/';

  FurnitureRepository() {
    _dio.interceptors.add(LoggingInterceptor());
    _dio.options.baseUrl = _baseUrl;
  }

  Future<List<Product>> getFurnitureList() async {
    final response = await _dio.get('products?limit=10&skip=10');
    final FurnitureDto dto = FurnitureDto.fromJson(response.data as Map<String, dynamic>);
    return dto.products ?? [];
  }
}